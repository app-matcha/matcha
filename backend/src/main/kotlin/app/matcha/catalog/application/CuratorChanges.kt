package app.matcha.catalog.application

import app.matcha.catalog.RestaurantUpdated
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantRepository
import app.matcha.platform.errors.NotFoundException
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Component
import java.util.UUID

/** What every curator edit does around the change itself: lock the place first, then record and announce the change. */
@Component
class CuratorChanges(
    private val restaurants: RestaurantRepository,
    private val events: ApplicationEventPublisher,
) {
    fun locked(id: UUID): Restaurant = restaurants.lock(id) ?: throw NotFoundException("No such restaurant")

    fun announce(
        restaurant: Restaurant,
        fields: List<String>,
    ) {
        restaurants.recordChange(restaurant.id, CURATOR, fields)
        if (restaurant.isAnnounced) events.publishEvent(RestaurantUpdated(restaurant.id, fields))
    }

    private companion object {
        const val CURATOR = "curator"
    }
}
