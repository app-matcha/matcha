package app.matcha.lists.application

import app.matcha.catalog.CuratorPlace
import app.matcha.catalog.RestaurantPhotos
import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ListRepository
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Instant
import java.time.ZoneId
import java.util.UUID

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
        return all.map { list ->
            AdminListRow(
                slug = list.slug,
                city = list.cityId,
                kind = list.kind.value,
                status = list.status.value,
                title = list.title,
                isFeatured = list.isFeatured,
                position = list.position,
                placeCount = list.items.size,
                startsAt = list.startsAt?.let(::startDay),
                endsAt = list.endsAt?.let(::endDay),
                badge = list.badgeSlug,
                issues = list.issues,
                coverPhotoUrl = list.coverOrFirstPickedPhotoUrl(catalog),
            )
        }
    }

    private fun CuratedList.coverOrFirstPickedPhotoUrl(catalog: Map<UUID, CuratorPlace>): String? {
        val photo = { ref: String, number: Int ->
            items
                .firstOrNull { it.restaurantRef == ref }
                ?.restaurantId
                ?.let { catalog[it] }
                ?.run { photoUrls.getOrNull(number - 1) }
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
            throw InvalidRequestException("The slug in the body must match the one in the path")
        }
        val result = import.run(listOf(file.copy(slug = slug))).single()
        if (result.status == null) throw InvalidRequestException(message = result.issues.joinToString("; "), code = "invalid_list")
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
            isFeatured = list.isFeatured,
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

    // NOTE: ends_at is the first instant after the last day, so the last day is the one before it.
    private fun endDay(at: Instant) = at.minusNanos(1).atZone(LISBON).toLocalDate()

    private companion object {
        val LISBON: ZoneId = ZoneId.of("Europe/Lisbon")
    }
}
