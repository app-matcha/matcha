package app.matcha.catalog.application

import app.matcha.catalog.RestaurantClosed
import app.matcha.catalog.RestaurantPublished
import app.matcha.catalog.RestaurantUpdated
import app.matcha.catalog.domain.BookingLinks
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.InvalidTransitionException
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.net.URI
import java.util.UUID

@Service
@Transactional
class Curation(
    private val catalog: CatalogRepository,
    private val events: ApplicationEventPublisher,
) {
    fun publish(id: UUID) {
        val restaurant = locked(id)
        if (restaurant.status !in setOf(RestaurantStatus.DRAFT, RestaurantStatus.PAUSED)) {
            throw InvalidTransitionException(restaurant.status, RestaurantStatus.LIVE)
        }
        val details = requireNotNull(catalog.details(id))
        val missing = PublishRules.missing(details)
        if (missing.isNotEmpty()) throw NotPublishableException(missing)
        catalog.setStatus(id, RestaurantStatus.LIVE)
        if (restaurant.publishedAt != null) {
            events.publishEvent(RestaurantUpdated(id, listOf("status")))
        } else {
            events.publishEvent(RestaurantPublished(id, requireNotNull(restaurant.areaId), details.tags.map { it.id }))
        }
    }

    fun pause(id: UUID) {
        val restaurant = locked(id)
        if (restaurant.status != RestaurantStatus.LIVE) throw InvalidTransitionException(restaurant.status, RestaurantStatus.PAUSED)
        catalog.setStatus(id, RestaurantStatus.PAUSED)
        events.publishEvent(RestaurantUpdated(id, listOf("status")))
    }

    fun close(
        id: UUID,
        reason: String,
    ) {
        val restaurant = locked(id)
        if (restaurant.status == RestaurantStatus.CLOSED) return
        catalog.setStatus(id, RestaurantStatus.CLOSED, reason)
        if (restaurant.isAnnounced) events.publishEvent(RestaurantClosed(id, reason))
    }

    /** Renames a place or moves it; a move finds its area again. */
    fun setPlace(
        id: UUID,
        name: String,
        location: GeoPoint?,
    ) {
        val restaurant = locked(id)
        val clean = name.trim()
        requireValidRequest(clean.isNotEmpty()) { "A place needs a name" }
        requireValidRequest(
            location == null || (location.lat in -MAX_LATITUDE..MAX_LATITUDE && location.lng in -MAX_LONGITUDE..MAX_LONGITUDE),
        ) {
            "Latitude must be between -90 and 90 and longitude between -180 and 180"
        }
        val changed =
            buildList {
                if (clean != restaurant.name) add("name")
                if (location != restaurant.location) add("location")
            }
        if (changed.isEmpty()) return
        catalog.save(restaurant.copy(name = clean, location = location))
        if ("location" in changed) catalog.assignArea(id)
        announce(restaurant, changed)
    }

    fun setTags(
        id: UUID,
        slugs: Collection<String>,
    ) {
        val restaurant = locked(id)
        val tags = catalog.tagsBySlug(slugs)
        val unknown = slugs.toSet() - tags.map { it.slug }.toSet()
        requireValidRequest(unknown.isEmpty()) { "Unknown tags: ${unknown.joinToString()}" }
        catalog.replaceTags(id, tags.map { it.id })
        announce(restaurant, listOf("tags"))
    }

    fun setInfo(
        id: UUID,
        info: RestaurantInfo,
    ) {
        val restaurant = locked(id)
        val clean =
            RestaurantInfo(
                address = info.address?.trim()?.ifEmpty { null },
                phone = info.phone?.trim()?.ifEmpty { null },
                website = info.website?.trim()?.ifEmpty { null },
                priceLevel = info.priceLevel,
            )
        requireValidRequest(clean.priceLevel == null || clean.priceLevel in 1..MAX_PRICE_LEVEL) {
            "Price level must be between 1 and $MAX_PRICE_LEVEL"
        }
        clean.website?.let { requireWebUrl(it) }
        val changed =
            buildList {
                if (clean.address != restaurant.address) add("address")
                if (clean.phone != restaurant.phone) add("phone")
                if (clean.website != restaurant.website) add("website")
                if (clean.priceLevel != restaurant.priceLevel) add("price_level")
            }
        if (changed.isEmpty()) return
        catalog.save(
            restaurant.copy(address = clean.address, phone = clean.phone, website = clean.website, priceLevel = clean.priceLevel),
        )
        announce(restaurant, changed)
    }

    fun setHours(
        id: UUID,
        hours: List<OpeningInterval>,
    ) {
        val restaurant = locked(id)
        requireValidRequest(
            hours.none { it.opensMinute == it.closesMinute },
        ) { "An opening interval cannot open and close at the same minute" }
        requireValidRequest(hours.distinctBy { it.weekday to it.opensMinute }.size == hours.size) { "Opening intervals must not repeat" }
        val order = compareBy<OpeningInterval>({ it.weekday }, { it.opensMinute })
        val current =
            catalog
                .details(id)
                ?.hours
                ?.intervals
                .orEmpty()
        if (hours.sortedWith(order) == current.sortedWith(order)) return
        catalog.replaceHours(id, hours)
        announce(restaurant, listOf("hours"))
    }

    fun setBookingLink(
        id: UUID,
        url: String?,
        provider: String? = null,
    ): Boolean {
        val restaurant = locked(id)
        val link =
            url?.takeIf { it.isNotBlank() }?.let {
                BookingLinks.normalise(it) ?: throw InvalidRequestException("Booking links must be https links")
            }
        val name = link?.let { provider?.let(BookingLinks::providerName) ?: BookingLinks.provider(it) }
        if (link == restaurant.bookingUrl && name == restaurant.bookingProvider) return false
        catalog.save(restaurant.copy(bookingUrl = link, bookingProvider = name))
        announce(restaurant, listOf("booking"))
        return true
    }

    fun setMenu(
        id: UUID,
        priceRange: String?,
        menuUrl: String?,
    ) {
        val restaurant = locked(id)
        requireValidRequest(priceRange == null || PRICE_RANGE.matches(priceRange)) { "Price ranges look like €15–20 or €50+" }
        menuUrl?.let { requireWebUrl(it) }
        val changed =
            buildList {
                if (priceRange != restaurant.priceRange) add("price_range")
                if (menuUrl != restaurant.menuUrl) add("menu_url")
            }
        if (changed.isEmpty()) return
        catalog.save(restaurant.copy(priceRange = priceRange, menuUrl = menuUrl))
        announce(restaurant, changed)
    }

    fun setMenuPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        val restaurant = locked(id)
        urls.forEach(::requireHttps)
        catalog.replaceMenuPhotos(id, urls)
        announce(restaurant, listOf("menu_photos"))
    }

    fun setHeroPhoto(
        id: UUID,
        url: String,
    ) {
        val restaurant = locked(id)
        requireHttps(url)
        catalog.save(restaurant.copy(heroPhotoUrl = url))
        announce(restaurant, listOf("hero_photo"))
    }

    fun setPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        val restaurant = locked(id)
        urls.forEach(::requireHttps)
        catalog.replacePhotos(id, urls)
        announce(restaurant, listOf("photos"))
    }

    fun setDishes(
        id: UUID,
        dishes: List<Dish>,
    ) {
        val restaurant = locked(id)
        requireValidRequest(
            dishes.all {
                it.name.isNotBlank() && (it.priceCents == null || it.priceCents >= 0)
            },
        ) { "Dishes need a name and a price of 0 or more" }
        dishes.mapNotNull { it.photoUrl }.forEach(::requireHttps)
        catalog.replaceDishes(id, dishes)
        announce(restaurant, listOf("dishes"))
    }

    private fun announce(
        restaurant: Restaurant,
        fields: List<String>,
    ) {
        catalog.recordChange(restaurant.id, "curator", fields)
        if (restaurant.isAnnounced) events.publishEvent(RestaurantUpdated(restaurant.id, fields))
    }

    private fun requireWebUrl(url: String) {
        val uri = runCatching { URI(url) }.getOrNull()
        requireValidRequest(uri != null && uri.scheme in setOf("https", "http") && !uri.host.isNullOrBlank() && uri.userInfo == null) {
            "Websites must be absolute http or https URLs"
        }
    }

    private fun requireHttps(url: String) {
        val uri = runCatching { URI(url) }.getOrNull()
        requireValidRequest(uri != null && uri.scheme == "https" && !uri.host.isNullOrBlank() && uri.userInfo == null) {
            "Photo URLs must be absolute https URLs"
        }
    }

    private fun locked(id: UUID) = catalog.lock(id) ?: throw NotFoundException("No such restaurant")

    private companion object {
        const val MAX_PRICE_LEVEL = 4
        const val MAX_LATITUDE = 90.0
        const val MAX_LONGITUDE = 180.0
        val PRICE_RANGE = Regex("""^€\d+(–\d+|\+)$""")
    }
}
