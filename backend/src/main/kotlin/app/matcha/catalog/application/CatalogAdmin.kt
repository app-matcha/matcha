package app.matcha.catalog.application

import app.matcha.catalog.Point
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.HighlightRepository
import app.matcha.catalog.domain.InvalidTransitionException
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.catalog.domain.RestaurantRepository
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Slugs
import app.matcha.platform.errors.ConflictException
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Instant
import java.util.UUID

data class AdminRestaurantRow(
    val id: UUID,
    val slug: String,
    val name: String,
    val status: String,
    val area: String?,
    val heroPhotoUrl: String?,
    val highlight: String?,
    val source: String?,
    val externalId: String?,
    /** What stops the place from going live, as publish names it. */
    val missing: List<String>,
)

data class AdminRestaurantPage(
    val total: Int,
    val items: List<AdminRestaurantRow>,
)

data class AdminHours(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
)

data class AdminDish(
    val name: String,
    val priceCents: Int?,
    val photoUrl: String?,
)

data class AdminRestaurantView(
    val id: UUID,
    val slug: String,
    val status: String,
    val statusReason: String?,
    val name: String,
    val address: String?,
    val phone: String?,
    val website: String?,
    val location: Point?,
    val areaId: String?,
    val areaName: String?,
    val priceLevel: Int?,
    val priceRange: String?,
    val menuUrl: String?,
    val bookingUrl: String?,
    val bookingProvider: String?,
    val heroPhotoUrl: String?,
    val photos: List<String>,
    val menuPhotos: List<String>,
    val dishes: List<AdminDish>,
    val tags: List<String>,
    val hours: List<AdminHours>,
    val highlight: String?,
    val missing: List<String>,
    val source: String?,
    val externalId: String?,
    val publishedAt: Instant?,
    val verifiedAt: Instant?,
)

/** Everything a curator can change on a place. The whole set is sent; what did not change is left alone. */
data class AdminRestaurantInput(
    val name: String,
    val address: String? = null,
    val phone: String? = null,
    val website: String? = null,
    val location: Point? = null,
    val priceLevel: Int? = null,
    val priceRange: String? = null,
    val menuUrl: String? = null,
    val bookingUrl: String? = null,
    val heroPhotoUrl: String? = null,
    val photos: List<String> = emptyList(),
    val menuPhotos: List<String> = emptyList(),
    val dishes: List<AdminDish> = emptyList(),
    val tags: List<String> = emptyList(),
    val hours: List<AdminHours> = emptyList(),
    val highlight: String? = null,
)

data class NewPlaceInput(
    val name: String,
    val location: Point? = null,
)

/** The admin page's view of the catalog: any place in any status, edited through [Curation] and [CuratedPhotos]. */
@Service
@Transactional
class CatalogAdmin(
    private val restaurants: RestaurantRepository,
    private val finder: RestaurantFinder,
    private val highlights: HighlightRepository,
    private val curation: Curation,
    private val photos: CuratedPhotos,
) {
    @Transactional(readOnly = true)
    fun browse(
        text: String?,
        status: String?,
        limit: Int,
        offset: Int,
    ): AdminRestaurantPage {
        val wanted =
            status?.takeIf { it.isNotBlank() }?.let { value ->
                RestaurantStatus.entries.firstOrNull { it.value == value }
                    ?: throw InvalidRequestException("status must be draft, live, paused or closed")
            }
        val (total, ids) = finder.browse(text, wanted, limit.coerceIn(1, MAX_PAGE_SIZE), offset.coerceAtLeast(0))
        val marks = highlights.highlights(ids)
        return AdminRestaurantPage(total, ids.mapNotNull { id -> finder.details(id)?.adminRow(marks[id]) })
    }

    @Transactional(readOnly = true)
    fun restaurant(id: UUID): AdminRestaurantView {
        val details = finder.details(id) ?: throw NotFoundException(NO_SUCH_RESTAURANT)
        return details.adminView(highlights.highlights(listOf(id))[id])
    }

    /** A place that no scrape found, such as a new opening. It starts as a draft. */
    fun create(input: NewPlaceInput): AdminRestaurantView {
        val name = input.name.trim()
        requireValidRequest(name.isNotEmpty()) { "A place needs a name" }
        val id = UUID.randomUUID()
        restaurants.insert(NewRestaurant(id, Slugs.unique(name, restaurants::slugTaken), name, MANUAL, id.toString()))
        input.location?.let { curation.setPlace(id, name, GeoPoint(it.lat, it.lng)) }
        return restaurant(id)
    }

    fun update(
        id: UUID,
        input: AdminRestaurantInput,
    ): AdminRestaurantView {
        val current = finder.details(id) ?: throw NotFoundException(NO_SUCH_RESTAURANT)
        val r = current.restaurant
        curation.setPlace(id, input.name, input.location?.let { GeoPoint(it.lat, it.lng) })
        curation.setInfo(id, RestaurantInfo(input.address, input.phone, input.website, input.priceLevel))
        curation.setMenu(id, input.priceRange.blankToNull(), input.menuUrl.blankToNull())
        val booking = input.bookingUrl.blankToNull()
        if (booking != r.bookingUrl) curation.setBookingLink(id, booking)
        curation.setHours(id, input.hours.map(::openingInterval))
        val tags =
            input.tags
                .map { it.trim() }
                .filter { it.isNotEmpty() }
                .distinct()
        if (tags.toSet() != current.tags.map { it.slug }.toSet()) curation.setTags(id, tags)
        val hero = input.heroPhotoUrl.blankToNull()
        if (hero != r.heroPhotoUrl) {
            photos.setHeroPhoto(id, hero ?: throw InvalidRequestException("A place keeps its hero photo; pick another one instead"))
        }
        val gallery = input.photos.mapNotNull { it.blankToNull() }
        if (gallery != current.photoUrls) photos.setPhotos(id, gallery)
        val menuPhotos = input.menuPhotos.mapNotNull { it.blankToNull() }
        if (menuPhotos != current.menuPhotoUrls) photos.setMenuPhotos(id, menuPhotos)
        val dishes = input.dishes.map { Dish(it.name.trim(), it.priceCents, it.photoUrl.blankToNull()) }
        if (dishes != current.dishes) photos.setDishes(id, dishes)
        val highlight =
            input.highlight.blankToNull()?.let {
                Highlight.fromValue(it) ?: throw InvalidRequestException("highlight must be hot, new or empty")
            }
        if (highlight != highlights.highlights(listOf(id))[id]) highlights.setHighlight(id, highlight)
        return restaurant(id)
    }

    fun publish(id: UUID): AdminRestaurantView {
        transition { curation.publish(id) }
        return restaurant(id)
    }

    fun pause(id: UUID): AdminRestaurantView {
        transition { curation.pause(id) }
        return restaurant(id)
    }

    fun close(
        id: UUID,
        reason: String?,
    ): AdminRestaurantView {
        curation.close(id, reason.blankToNull() ?: "closed_by_curator")
        return restaurant(id)
    }

    private fun transition(change: () -> Unit) {
        try {
            change()
        } catch (e: NotPublishableException) {
            throw ConflictException("not_publishable", e.message.orEmpty(), mapOf("missing" to e.missing), e)
        } catch (e: InvalidTransitionException) {
            throw ConflictException("invalid_transition", e.message.orEmpty(), cause = e)
        }
    }

    private fun openingInterval(hours: AdminHours): OpeningInterval {
        requireValidRequest(hours.weekday in 1..OpeningInterval.DAYS_PER_WEEK) { "weekday must be 1 to 7" }
        requireValidRequest(hours.opensMinute in 0 until OpeningInterval.MINUTES_PER_DAY) { "opens_minute must be within the day" }
        requireValidRequest(hours.closesMinute in 1..OpeningInterval.MINUTES_PER_DAY) { "closes_minute must be within the day" }
        return OpeningInterval(hours.weekday, hours.opensMinute, hours.closesMinute)
    }

    private companion object {
        const val MANUAL = "matcha"
        const val MAX_PAGE_SIZE = 200
        const val NO_SUCH_RESTAURANT = "No such restaurant"
    }
}
