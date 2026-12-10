package app.matcha.catalog.application

import app.matcha.catalog.domain.AreaSummary
import app.matcha.catalog.domain.BookingLinks
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.TagKind
import app.matcha.platform.web.BadRequestException
import app.matcha.platform.web.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.time.ZoneId
import java.util.UUID

data class AreaView(
    val id: String,
    val name: String,
    val city: String,
    val placeCount: Int,
    val distanceM: Int?,
)

data class TagView(
    val id: UUID,
    val kind: String,
    val slug: String,
    val label: String,
)

data class PointView(
    val lat: Double,
    val lng: Double,
)

data class HoursView(
    val weekday: Int,
    val opens: String,
    val closes: String,
)

data class BookingView(
    val provider: String,
    val url: String,
)

data class DishView(
    val name: String,
    val priceCents: Int?,
    val photoUrl: String?,
)

data class RestaurantDetailView(
    val id: UUID,
    val slug: String,
    val name: String,
    val cuisineLine: String?,
    val category: String?,
    val priceLevel: Int?,
    val area: String?,
    val closesAt: String?,
    val isOpenNow: Boolean?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String>,
    val location: PointView?,
    val address: String?,
    val phone: String?,
    val dishes: List<DishView>,
    val hours: List<HoursView>,
    val booking: BookingView?,
)

@Service
@Transactional(readOnly = true)
class CatalogQueries(
    private val catalog: CatalogRepository,
    private val clock: Clock,
) {
    fun areas(
        lat: Double?,
        lng: Double?,
    ): List<AreaView> {
        if ((lat == null) != (lng == null)) throw BadRequestException("invalid_request", "Give both lat and lng, or neither")
        if (lat != null && lat !in -90.0..90.0) throw BadRequestException("invalid_request", "lat must be between -90 and 90")
        if (lng != null && lng !in -180.0..180.0) throw BadRequestException("invalid_request", "lng must be between -180 and 180")
        val near = if (lat != null && lng != null) GeoPoint(lat, lng) else null
        return catalog.areas(near).map { it.view() }
    }

    fun tags(): List<TagView> = catalog.tags().map { TagView(it.id, it.kind.value, it.slug, it.label) }

    fun restaurant(id: UUID): RestaurantDetailView {
        val details =
            catalog.details(id)?.takeIf { it.restaurant.status == RestaurantStatus.LIVE } ?: throw NotFoundException("No such restaurant")
        val restaurant = details.restaurant
        val now = clock.instant().atZone(ZoneId.of(details.timezone ?: DEFAULT_ZONE))
        val closesAt = details.hours.closesAt(now)
        return RestaurantDetailView(
            id = restaurant.id,
            slug = restaurant.slug,
            name = restaurant.name,
            cuisineLine =
                details.tags
                    .filter { it.kind == TagKind.CUISINE }
                    .joinToString(" · ") { it.label }
                    .ifEmpty { null },
            category = details.tags.firstOrNull { it.kind == TagKind.CATEGORY }?.label,
            priceLevel = restaurant.priceLevel,
            area = details.areaName,
            closesAt = closesAt?.let(OpeningHours::closingLabel),
            isOpenNow = if (details.hours.isKnown) closesAt != null else null,
            heroPhotoUrl = restaurant.heroPhotoUrl,
            photoUrls = details.photoUrls,
            location = restaurant.location?.let { PointView(it.lat, it.lng) },
            address = restaurant.address,
            phone = restaurant.phone,
            dishes = details.dishes.map { DishView(it.name, it.priceCents, it.photoUrl) },
            hours =
                details.hours.intervals.map {
                    HoursView(it.weekday, OpeningInterval.format(it.opensMinute), OpeningInterval.format(it.closesMinute))
                },
            booking = restaurant.bookingUrl?.let { BookingView(BookingLinks.THE_FORK, it) },
        )
    }

    private fun AreaSummary.view() = AreaView(id, name, city, placeCount, distanceM)

    private companion object {
        const val DEFAULT_ZONE = "Europe/Lisbon"
    }
}
