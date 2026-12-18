package app.matcha.catalog

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A published restaurant closed, by a curator or because its source says it closed for good. */
@EventType(name = "restaurant.closed", topic = Topic.CATALOG)
data class RestaurantClosed(
    override val restaurantId: UUID,
    /** Why it closed. */
    val reason: String,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent
