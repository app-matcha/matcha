package app.matcha.catalog.application

import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.HighlightRepository
import app.matcha.catalog.domain.InvalidTransitionException
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantDetails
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
import java.util.UUID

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
        val (total, ids) =
            finder.browse(
                text = text,
                status = wanted,
                limit = limit.coerceIn(minimumValue = 1, maximumValue = MAX_PAGE_SIZE),
                offset = offset.coerceAtLeast(0),
            )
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
        restaurants.insert(
            NewRestaurant(
                id = id,
                slug = Slugs.unique(name, restaurants::slugTaken),
                name = name,
                source = MANUAL,
                externalId = id.toString(),
            ),
        )
        input.location?.let { curation.setPlace(id, name, GeoPoint(lat = it.lat, lng = it.lng)) }
        return restaurant(id)
    }

    fun update(
        id: UUID,
        input: AdminRestaurantInput,
    ): AdminRestaurantView {
        val current = finder.details(id) ?: throw NotFoundException(NO_SUCH_RESTAURANT)
        updateContent(current, input)
        updatePhotos(current, input)
        val highlight = input.highlight.blankToNull()?.let { Highlight.fromValue(it) ?: throw InvalidRequestException(BAD_HIGHLIGHT) }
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

    private fun updateContent(
        current: RestaurantDetails,
        input: AdminRestaurantInput,
    ) {
        val id = current.restaurant.id
        curation.setPlace(id, input.name, input.location?.let { GeoPoint(lat = it.lat, lng = it.lng) })
        curation.setInfo(
            id,
            RestaurantInfo(address = input.address, phone = input.phone, website = input.website, priceLevel = input.priceLevel),
        )
        curation.setMenu(id = id, priceRange = input.priceRange.blankToNull(), menuUrl = input.menuUrl.blankToNull())
        val booking = input.bookingUrl.blankToNull()
        if (booking != current.restaurant.bookingUrl) curation.setBookingLink(id, booking)
        curation.setHours(id, input.hours.map(::openingInterval))
        val tags = input.tags.mapNotNull { it.blankToNull() }.distinct()
        if (tags.toSet() != current.tags.map { it.slug }.toSet()) curation.setTags(id, tags)
    }

    private fun updatePhotos(
        current: RestaurantDetails,
        input: AdminRestaurantInput,
    ) {
        val id = current.restaurant.id
        val hero = input.heroPhotoUrl.blankToNull()
        if (hero != current.restaurant.heroPhotoUrl) {
            photos.setHeroPhoto(id, hero ?: throw InvalidRequestException("A place keeps its hero photo; pick another one instead"))
        }
        val gallery = input.photos.mapNotNull { it.blankToNull() }
        if (gallery != current.photoUrls) photos.setPhotos(id, gallery)
        val menuPhotos = input.menuPhotos.mapNotNull { it.blankToNull() }
        if (menuPhotos != current.menuPhotoUrls) photos.setMenuPhotos(id, menuPhotos)
        val dishes = input.dishes.map { Dish(name = it.name.trim(), priceCents = it.priceCents, photoUrl = it.photoUrl.blankToNull()) }
        if (dishes != current.dishes) photos.setDishes(id, dishes)
    }

    private fun transition(change: () -> Unit) {
        try {
            change()
        } catch (e: NotPublishableException) {
            throw ConflictException(
                code = "not_publishable",
                message = e.message.orEmpty(),
                properties = mapOf("missing" to e.missing),
                cause = e,
            )
        } catch (e: InvalidTransitionException) {
            throw ConflictException(code = "invalid_transition", message = e.message.orEmpty(), cause = e)
        }
    }

    private fun openingInterval(hours: AdminHours): OpeningInterval {
        requireValidRequest(hours.weekday in 1..OpeningInterval.DAYS_PER_WEEK) { "weekday must be 1 to 7" }
        requireValidRequest(hours.opensMinute in 0 until OpeningInterval.MINUTES_PER_DAY) { "opens_minute must be within the day" }
        requireValidRequest(hours.closesMinute in 1..OpeningInterval.MINUTES_PER_DAY) { "closes_minute must be within the day" }
        return OpeningInterval(weekday = hours.weekday, opensMinute = hours.opensMinute, closesMinute = hours.closesMinute)
    }

    private companion object {
        const val MANUAL = "matcha"
        const val MAX_PAGE_SIZE = 200
        const val NO_SUCH_RESTAURANT = "No such restaurant"
        const val BAD_HIGHLIGHT = "highlight must be hot, new or empty"
    }
}
