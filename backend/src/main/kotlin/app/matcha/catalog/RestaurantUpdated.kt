package app.matcha.catalog

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A published restaurant changed. */
@EventType(name = "restaurant.updated", topic = Topic.CATALOG)
data class RestaurantUpdated(
    override val restaurantId: UUID,
    /** The fields that changed. */
    val changed: List<String>,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent
