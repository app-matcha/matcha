package app.matcha.lists.application

import app.matcha.catalog.CuratorPlace
import app.matcha.catalog.RestaurantPhotos
import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ListRepository
import app.matcha.platform.web.BadRequestException
import app.matcha.platform.web.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.util.UUID

data class AdminListRow(
    val slug: String,
    val city: String,
    val kind: String,
    val status: String,
    val title: String,
    val featured: Boolean,
    val position: Int,
    val placeCount: Int,
    val startsAt: LocalDate?,
    val endsAt: LocalDate?,
    val badge: String?,
    val issues: List<String>,
    val coverPhotoUrl: String?,
)

data class AdminListPlace(
    val restaurant: String,
    val placeId: String?,
    val name: String,
    val tag: String?,
    val layout: String,
    val blurb: String,
    val order: String?,
    val photos: List<Int>,
    /** The catalog place it points at, or null when it is not in the catalog. */
    val restaurantId: UUID?,
    val restaurantStatus: String?,
    /** The place's photos by number: the first is photo 1. */
    val photoUrls: List<String>,
)

/** A list the way its YAML file writes it, plus what the catalog knows about each place. */
data class AdminListView(
    val slug: String,
    val city: String,
    val kind: String,
    val status: String,
    val checked: LocalDate?,
    val title: String,
    val lede: String?,
    val closing: String?,
    val cover: String?,
    /** Days in Lisbon, both included, as list files write them. */
    val startsAt: LocalDate?,
    val endsAt: LocalDate?,
    val badge: String?,
    val featured: Boolean,
    val position: Int,
    val issues: List<String>,
    val places: List<AdminListPlace>,
)

data class AdminListSaved(
    val status: String,
    val issues: List<String>,
    val list: AdminListView,
)

@Service
class ListAdmin(
    private val lists: ListRepository,
    private val import: ListImport,
    private val places: RestaurantPhotos,
) {
    @Transactional(readOnly = true)
    fun all(): List<AdminListRow> {
        val all = lists.all()
        val catalog = places.curatorPlaces(all.flatMap { list -> list.items.mapNotNull { it.restaurantId } })
        return all.map {
            AdminListRow(
                slug = it.slug,
                city = it.cityId,
                kind = it.kind.value,
                status = it.status.value,
                title = it.title,
                featured = it.featured,
                position = it.position,
                placeCount = it.items.size,
                startsAt = it.startsAt?.let(::startDay),
                endsAt = it.endsAt?.let(::endDay),
                badge = it.badgeSlug,
                issues = it.issues,
                coverPhotoUrl = it.coverUrl(catalog),
            )
        }
    }

    /** The cover photo, else the first place's first picked photo. */
    private fun CuratedList.coverUrl(catalog: Map<UUID, CuratorPlace>): String? {
        val photo = { ref: String, number: Int ->
            items
                .firstOrNull { it.restaurantRef == ref }
                ?.restaurantId
                ?.let { catalog[it] }
                ?.photoUrls
                ?.getOrNull(number - 1)
        }
        return cover?.let { photo(it.restaurantRef, it.number) }
            ?: items.firstOrNull()?.let { photo(it.restaurantRef, it.photos.firstOrNull() ?: 1) }
    }

    @Transactional(readOnly = true)
    fun list(slug: String): AdminListView = view(lists.bySlug(slug) ?: throw NotFoundException("No such list"))

    /** Saves the whole list. Like an import, it goes live only when asked and nothing stops it. */
    fun save(
        slug: String,
        file: ListFile,
    ): AdminListSaved {
        if (file.slug != null && file.slug.trim() != slug) {
            throw BadRequestException("invalid_request", "The slug in the body must match the one in the path")
        }
        val result = import.run(listOf(file.copy(slug = slug))).single()
        if (result.status == null) throw BadRequestException("invalid_list", result.issues.joinToString("; "))
        return AdminListSaved(result.status, result.issues, list(slug))
    }

    @Transactional
    fun delete(slug: String) {
        if (!lists.delete(slug)) throw NotFoundException("No such list")
    }

    private fun view(list: CuratedList): AdminListView {
        val catalog = places.curatorPlaces(list.items.mapNotNull { it.restaurantId })
        return AdminListView(
            slug = list.slug,
            city = list.cityId,
            kind = list.kind.value,
            status = list.status.value,
            checked = list.checkedOn,
            title = list.title,
            lede = list.lede,
            closing = list.closing,
            cover = list.cover?.let { "${it.restaurantRef}/${it.number}" },
            startsAt = list.startsAt?.let(::startDay),
            endsAt = list.endsAt?.let(::endDay),
            badge = list.badgeSlug,
            featured = list.featured,
            position = list.position,
            issues = list.issues,
            places =
                list.items.map { item ->
                    val place = item.restaurantId?.let { catalog[it] }
                    AdminListPlace(
                        restaurant = item.restaurantRef,
                        placeId = item.placeId,
                        name = item.name,
                        tag = item.tag,
                        layout = item.layout.value,
                        blurb = item.blurb,
                        order = item.orderLine,
                        photos = item.photos,
                        restaurantId = item.restaurantId,
                        restaurantStatus = place?.status,
                        photoUrls = place?.photoUrls.orEmpty(),
                    )
                },
        )
    }

    private fun startDay(at: Instant) = at.atZone(LISBON).toLocalDate()

    /** ends_at is the first instant after the last day, so the last day is the one before it. */
    private fun endDay(at: Instant) = at.minusNanos(1).atZone(LISBON).toLocalDate()

    private companion object {
        val LISBON: ZoneId = ZoneId.of("Europe/Lisbon")
    }
}
