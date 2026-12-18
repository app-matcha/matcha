package app.matcha.catalog.application

import app.matcha.catalog.CardCandidate
import app.matcha.catalog.CardQuery
import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantFits
import app.matcha.catalog.RestaurantLookup
import app.matcha.catalog.domain.AreaSummary
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.DeckQuery
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantDetails
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.TagKind
import app.matcha.platform.web.BadRequestException
import app.matcha.platform.web.NotFoundException
import org.springframework.beans.factory.ObjectProvider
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

data class ExploreView(
    val hot: List<RestaurantCard>,
    val new: List<RestaurantCard>,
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
    val priceRange: String?,
    val area: String?,
    val closesAt: String?,
    val isOpenNow: Boolean?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String>,
    val location: Point?,
    val address: String?,
    val phone: String?,
    val menuUrl: String?,
    val menuPhotoUrls: List<String>,
    val dishes: List<DishView>,
    val hours: List<HoursView>,
    val booking: BookingView?,
    val tasteFit: Int?,
    val summaryReason: MatchReason?,
    val matchReasons: List<MatchReason>?,
)

@Service
@Transactional(readOnly = true)
class CatalogQueries(
    private val catalog: CatalogRepository,
    private val clock: Clock,
    private val fits: ObjectProvider<RestaurantFits>,
) : RestaurantCards,
    RestaurantLookup {
    fun areas(
        lat: Double?,
        lng: Double?,
    ): List<AreaView> = catalog.areas(point(lat, lng)).map { it.view() }

    private fun point(
        lat: Double?,
        lng: Double?,
    ): GeoPoint? {
        if ((lat == null) != (lng == null)) throw BadRequestException("invalid_request", "Give both lat and lng, or neither")
        if (lat != null && lat !in -90.0..90.0) throw BadRequestException("invalid_request", "lat must be between -90 and 90")
        if (lng != null && lng !in -180.0..180.0) throw BadRequestException("invalid_request", "lng must be between -180 and 180")
        return if (lat != null && lng != null) GeoPoint(lat, lng) else null
    }

    fun tags(): List<TagView> = catalog.tags().map { TagView(it.id, it.kind.value, it.slug, it.label) }

    /** The live places a curator marked hot or new, nearest to [lat] and [lng] first when given. */
    fun explore(
        lat: Double?,
        lng: Double?,
    ): ExploreView {
        val near = point(lat, lng)?.let { Point(it.lat, it.lng) }
        return ExploreView(shelf(Highlight.HOT, near), shelf(Highlight.NEW, near))
    }

    private fun shelf(
        kind: Highlight,
        near: Point?,
    ): List<RestaurantCard> {
        val ids = catalog.highlighted(kind)
        if (ids.isEmpty()) return emptyList()
        return cards(candidates(CardQuery(null, near, null, ids.size, emptySet(), only = ids)))
    }

    /** Live places whose name, cuisine or category contains [q], nearest first when a location is given. */
    fun search(
        q: String,
        lat: Double?,
        lng: Double?,
        limit: Int,
    ): List<RestaurantCard> {
        val text = q.trim()
        if (text.length < MIN_SEARCH_LENGTH) throw BadRequestException("invalid_request", "q needs at least 2 characters")
        if (limit !in 1..MAX_SEARCH_LIMIT) throw BadRequestException("invalid_request", "limit must be between 1 and 50")
        return catalog.search(text, point(lat, lng), limit).mapNotNull { liveDetails(it.id)?.card(it.distanceM) }
    }

    override fun candidates(query: CardQuery): List<CardCandidate> {
        val entries =
            catalog.deck(
                DeckQuery(
                    query.areaId,
                    query.near?.let { GeoPoint(it.lat, it.lng) },
                    query.radiusM,
                    query.limit,
                    query.excluded,
                    query.prices,
                    query.dietary,
                    query.beyondArea,
                    query.only,
                ),
            )
        val hours = catalog.hours(entries.map { it.id })
        return entries.mapNotNull { entry ->
            val local = hours[entry.id] ?: return@mapNotNull null
            val now = clock.instant().atZone(ZoneId.of(local.timezone ?: DEFAULT_ZONE))
            if (query.openNow && !local.hours.isOpen(now)) return@mapNotNull null
            if (query.lateNight && !local.hours.isOpenLate(now)) return@mapNotNull null
            CardCandidate(entry.id, entry.distanceM, entry.awayM, if (local.hours.isKnown) local.hours.isOpen(now) else null)
        }
    }

    override fun cards(candidates: List<CardCandidate>): List<RestaurantCard> =
        candidates.mapNotNull { liveDetails(it.id)?.card(it.distanceM) }

    override fun live(ids: List<UUID>): List<RestaurantCard> = ids.mapNotNull { liveDetails(it)?.card(null) }

    override fun exists(id: UUID) = catalog.exists(id)

    override fun bySource(
        source: String,
        externalId: String,
    ): UUID? = catalog.findBySource(source, externalId)?.id

    override fun bySlug(slug: String): UUID? = catalog.idBySlug(slug)

    override fun traits(ids: Collection<UUID>) = catalog.traits(ids)

    override fun highlighted(ids: Collection<UUID>) = catalog.highlights(ids).keys

    private fun liveDetails(id: UUID) = catalog.details(id)?.takeIf { it.restaurant.status == RestaurantStatus.LIVE }

    fun restaurant(
        userId: UUID,
        id: UUID,
    ): RestaurantDetailView {
        val details = liveDetails(id) ?: throw NotFoundException("No such restaurant")
        val restaurant = details.restaurant
        val card = details.card(null)
        val fit = fits.ifAvailable?.fit(userId, card)
        return RestaurantDetailView(
            id = card.id,
            slug = card.slug,
            name = card.name,
            cuisineLine = card.cuisineLine,
            category = card.category,
            priceLevel = card.priceLevel,
            priceRange = restaurant.priceRange,
            area = card.area,
            closesAt = card.closesAt,
            isOpenNow = card.isOpenNow,
            heroPhotoUrl = card.heroPhotoUrl,
            photoUrls = card.photoUrls,
            location = card.location,
            address = restaurant.address,
            phone = restaurant.phone,
            menuUrl = restaurant.menuUrl,
            menuPhotoUrls = details.menuPhotoUrls,
            dishes = details.dishes.map { DishView(it.name, it.priceCents, it.photoUrl) },
            hours =
                details.hours.intervals.map {
                    HoursView(it.weekday, OpeningInterval.format(it.opensMinute), OpeningInterval.format(it.closesMinute))
                },
            booking = restaurant.bookingUrl?.let { BookingView(requireNotNull(restaurant.bookingProvider), it) },
            tasteFit = fit?.tasteFit,
            summaryReason = fit?.matchReasons?.firstOrNull(),
            matchReasons = fit?.matchReasons,
        )
    }

    private fun RestaurantDetails.card(distanceM: Int?): RestaurantCard {
        val now = clock.instant().atZone(ZoneId.of(timezone ?: DEFAULT_ZONE))
        val closesAt = hours.closesAt(now)
        return RestaurantCard(
            id = restaurant.id,
            slug = restaurant.slug,
            name = restaurant.name,
            cuisineLine =
                tags
                    .filter { it.kind == TagKind.CUISINE }
                    .joinToString(" · ") { it.label }
                    .ifEmpty { null },
            category = tags.firstOrNull { it.kind == TagKind.CATEGORY }?.label,
            priceLevel = restaurant.priceLevel,
            area = areaName,
            distanceM = distanceM,
            closesAt = closesAt?.let(OpeningHours::closingLabel),
            isOpenNow = if (hours.isKnown) closesAt != null else null,
            heroPhotoUrl = restaurant.heroPhotoUrl,
            photoUrls = photoUrls,
            location = restaurant.location?.let { Point(it.lat, it.lng) },
        )
    }

    private fun AreaSummary.view() = AreaView(id, name, city, placeCount, distanceM)

    private companion object {
        const val DEFAULT_ZONE = "Europe/Lisbon"
        const val MIN_SEARCH_LENGTH = 2
        const val MAX_SEARCH_LIMIT = 50
    }
}
