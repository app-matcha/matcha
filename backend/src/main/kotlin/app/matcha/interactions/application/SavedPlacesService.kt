package app.matcha.interactions.application

import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.interactions.RecommendationRejected
import app.matcha.interactions.RestaurantSaved
import app.matcha.interactions.RestaurantUnsaved
import app.matcha.interactions.SavedPlaces
import app.matcha.interactions.domain.SavedPlaceRepository
import app.matcha.platform.errors.NotFoundException
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

/** The places a person saved and the recommendations they turned down; each change is announced once. */
@Service
@Transactional
class SavedPlacesService(
    private val saved: SavedPlaceRepository,
    private val restaurants: RestaurantCards,
    private val events: ApplicationEventPublisher,
) : SavedPlaces {
    fun save(
        userId: UUID,
        restaurantId: UUID,
    ) {
        requireRestaurant(restaurantId)
        saveIfNew(userId, restaurantId)
    }

    override fun saveAll(
        userId: UUID,
        restaurantIds: Collection<UUID>,
    ) {
        restaurantIds.distinct().filter { restaurants.exists(it) }.forEach { saveIfNew(userId, it) }
    }

    fun unsave(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (saved.unsave(userId, restaurantId)) events.publishEvent(RestaurantUnsaved(userId, restaurantId))
    }

    fun reject(
        userId: UUID,
        restaurantId: UUID,
    ) {
        requireRestaurant(restaurantId)
        if (saved.reject(userId, restaurantId)) events.publishEvent(RecommendationRejected(userId, restaurantId))
    }

    @Transactional(readOnly = true)
    fun saved(userId: UUID): List<RestaurantCard> = restaurants.live(saved.savedIds(userId))

    /** Saves the place unless it is saved already, and announces it only when it was not. */
    fun saveIfNew(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (saved.save(userId, restaurantId)) events.publishEvent(RestaurantSaved(userId, restaurantId))
    }

    private fun requireRestaurant(id: UUID) {
        if (!restaurants.exists(id)) throw NotFoundException("No such restaurant")
    }
}
