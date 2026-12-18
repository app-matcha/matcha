package app.matcha.catalog

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import java.util.UUID

/** An event about one restaurant, keyed by it on the catalog topic. */
sealed interface RestaurantEvent : DomainEvent {
    /** The restaurant the event is about. */
    val restaurantId: UUID

    override fun aggregate() = AggregateRef(type = "restaurant", id = restaurantId.toString())

    override fun messageKey() = restaurantId.toString()

    override fun payloadExcludes() = setOf("restaurant_id")
}
