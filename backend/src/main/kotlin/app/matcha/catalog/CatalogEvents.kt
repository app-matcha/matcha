package app.matcha.catalog

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

sealed interface RestaurantEvent : DomainEvent {
    val restaurantId: UUID

    override fun aggregate() = AggregateRef("restaurant", restaurantId.toString())

    override fun messageKey() = restaurantId.toString()

    override fun payloadExcludes() = setOf("restaurant_id")
}

@EventType(name = "restaurant.published", topic = Topic.CATALOG)
data class RestaurantPublished(
    override val restaurantId: UUID,
    val areaId: String,
    val tagIds: List<UUID>,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent

@EventType(name = "restaurant.updated", topic = Topic.CATALOG)
data class RestaurantUpdated(
    override val restaurantId: UUID,
    val changed: List<String>,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent

@EventType(name = "restaurant.closed", topic = Topic.CATALOG)
data class RestaurantClosed(
    override val restaurantId: UUID,
    val reason: String,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent
