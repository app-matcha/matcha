package app.matcha.catalog.application

import app.matcha.catalog.RestaurantClosed
import app.matcha.catalog.RestaurantPublished
import app.matcha.catalog.RestaurantUpdated
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.InvalidTransitionException
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.platform.web.NotFoundException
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
        if (restaurant.status == RestaurantStatus.PAUSED) {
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
        if (restaurant.status != RestaurantStatus.DRAFT) events.publishEvent(RestaurantClosed(id, reason))
    }

    fun setTags(
        id: UUID,
        slugs: Collection<String>,
    ) {
        val restaurant = locked(id)
        val tags = catalog.tagsBySlug(slugs)
        val unknown = slugs.toSet() - tags.map { it.slug }.toSet()
        require(unknown.isEmpty()) { "Unknown tags: ${unknown.joinToString()}" }
        catalog.replaceTags(id, tags.map { it.id })
        announce(restaurant, "tags")
    }

    fun setHeroPhoto(
        id: UUID,
        url: String,
    ) {
        val restaurant = locked(id)
        requireHttps(url)
        catalog.save(restaurant.copy(heroPhotoUrl = url))
        announce(restaurant, "hero_photo")
    }

    fun setPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        val restaurant = locked(id)
        urls.forEach(::requireHttps)
        catalog.replacePhotos(id, urls)
        announce(restaurant, "photos")
    }

    fun setDishes(
        id: UUID,
        dishes: List<Dish>,
    ) {
        val restaurant = locked(id)
        require(dishes.all { it.name.isNotBlank() && (it.priceCents ?: 0) >= 0 }) { "Dishes need a name and a price of 0 or more" }
        dishes.mapNotNull { it.photoUrl }.forEach(::requireHttps)
        catalog.replaceDishes(id, dishes)
        announce(restaurant, "dishes")
    }

    private fun announce(
        restaurant: Restaurant,
        field: String,
    ) {
        catalog.recordChange(restaurant.id, "curator", listOf(field))
        if (restaurant.status in VISIBLE) events.publishEvent(RestaurantUpdated(restaurant.id, listOf(field)))
    }

    private fun requireHttps(url: String) {
        val uri = runCatching { URI(url) }.getOrNull()
        require(uri != null && uri.scheme == "https" && !uri.host.isNullOrBlank() && uri.userInfo == null) {
            "Photo URLs must be absolute https URLs"
        }
    }

    private fun locked(id: UUID) = catalog.lock(id) ?: throw NotFoundException("No such restaurant")

    private companion object {
        val VISIBLE = setOf(RestaurantStatus.LIVE, RestaurantStatus.PAUSED)
    }
}
