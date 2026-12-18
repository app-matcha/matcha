package app.matcha.lists.application

import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantLookup
import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ItemLayout
import app.matcha.lists.domain.ListItem
import app.matcha.lists.domain.ListKind
import app.matcha.lists.domain.ListRepository
import app.matcha.lists.domain.ListRules
import app.matcha.lists.domain.ListStatus
import app.matcha.lists.domain.PhotoRef
import org.springframework.stereotype.Service
import org.springframework.transaction.support.TransactionTemplate
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

/** One list as its file in the dataset repo writes it. */
data class ListFile(
    val slug: String?,
    val city: String?,
    val kind: String?,
    val status: String?,
    val checked: LocalDate?,
    val title: String?,
    val lede: String?,
    val closing: String?,
    val cover: String?,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badge: String?,
    val featured: Boolean,
    val position: Int,
    val places: List<ListFilePlace>,
    /** Fields the file has but that could not be read, such as a date that is not a date; the list is not imported. */
    val unreadable: List<String> = emptyList(),
)

data class ListFilePlace(
    val restaurant: String?,
    val placeId: String?,
    val name: String?,
    val tag: String?,
    val layout: String?,
    val blurb: String?,
    val order: String?,
    val photos: List<Int>,
)

data class ListImportResult(
    val slug: String,
    /** The status the list was saved with, or null when the file could not be read. */
    val status: String?,
    val issues: List<String>,
)

@Service
class ListImport(
    private val lists: ListRepository,
    private val lookup: RestaurantLookup,
    private val restaurants: RestaurantCards,
    private val tx: TransactionTemplate,
) {
    fun run(files: List<ListFile>): List<ListImportResult> = files.map { file -> tx.execute { import(file) } }

    private fun import(file: ListFile): ListImportResult {
        val slug = file.slug?.trim().orEmpty()
        val errors = errors(file, slug)
        if (errors.isNotEmpty()) return ListImportResult(slug.ifEmpty { "(no slug)" }, null, errors)
        val items =
            file.places.mapIndexed { i, place ->
                val ref = requireNotNull(place.restaurant).trim()
                val placeId = place.placeId?.trim()?.takeIf { it.isNotEmpty() }
                ListItem(
                    position = i + 1,
                    restaurantId = placeId?.let(lookup::byPlaceId) ?: lookup.byReference(ref),
                    restaurantRef = ref,
                    placeId = placeId,
                    name = place.name?.trim()?.takeIf { it.isNotEmpty() } ?: ref,
                    tag = place.tag?.trim()?.takeIf { it.isNotEmpty() },
                    blurb = place.blurb?.trim().orEmpty(),
                    orderLine = place.order?.trim()?.takeIf { it.isNotEmpty() },
                    layout = requireNotNull(ItemLayout.fromValue(place.layout)),
                    photos = place.photos,
                )
            }
        val requested = ListStatus.fromValue(file.status) ?: ListStatus.DRAFT
        val draft =
            CuratedList(
                id = lists.idBySlug(slug) ?: UUID.randomUUID(),
                slug = slug,
                cityId = requireNotNull(file.city).trim(),
                kind = requireNotNull(ListKind.fromValue(file.kind)),
                status = ListStatus.DRAFT,
                title = requireNotNull(file.title).trim(),
                lede = file.lede?.trim()?.takeIf { it.isNotEmpty() },
                closing = file.closing?.trim()?.takeIf { it.isNotEmpty() },
                cover = file.cover?.let(PhotoRef::parse),
                startsAt = file.startsAt,
                endsAt = file.endsAt,
                badgeSlug = file.badge?.trim()?.takeIf { it.isNotEmpty() },
                featured = file.featured,
                position = file.position,
                checkedOn = file.checked,
                issues = emptyList(),
                items = items,
            )
        val live = restaurants.live(items.mapNotNull { it.restaurantId }.distinct()).map { it.id }.toSet()
        val issues = ListRules.issues(draft, live)
        val status =
            when {
                requested == ListStatus.ARCHIVED -> ListStatus.ARCHIVED
                requested == ListStatus.LIVE && issues.isEmpty() -> ListStatus.LIVE
                else -> ListStatus.DRAFT
            }
        lists.save(draft.copy(status = status, issues = issues))
        return ListImportResult(slug, status.value, issues)
    }

    private fun errors(
        file: ListFile,
        slug: String,
    ): List<String> {
        val errors = file.unreadable.toMutableList()
        if (!SLUG.matches(slug)) errors += "slug must be lowercase words joined by hyphens"
        if (file.city.isNullOrBlank()) errors += "city is missing"
        if (ListKind.fromValue(file.kind) == null) errors += "kind must be ranked or tagged"
        if (file.status != null && ListStatus.fromValue(file.status) == null) errors += "status must be draft, live or archived"
        if (file.title.isNullOrBlank()) errors += "title is missing"
        if (file.cover != null && PhotoRef.parse(file.cover) == null) errors += "cover must look like <restaurant>/<photo number>"
        if (file.startsAt != null && file.endsAt != null && !file.startsAt.isBefore(file.endsAt)) {
            errors += "starts_at must be before ends_at"
        }
        file.places.forEachIndexed { i, place -> errors += placeErrors("place ${i + 1}", place) }
        return errors
    }

    private fun placeErrors(
        label: String,
        place: ListFilePlace,
    ): List<String> =
        buildList {
            if (place.restaurant.isNullOrBlank()) add("$label: restaurant is missing")
            if (ItemLayout.fromValue(place.layout) == null) add("$label: layout must be lead, inset or pair")
            if (place.photos.any { it < 1 }) add("$label: photo numbers start at 1")
        }

    private companion object {
        val SLUG = Regex("^[a-z0-9]+(-[a-z0-9]+)*$")
    }
}
