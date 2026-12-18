package app.matcha.catalog

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A restaurant went live. */
@EventType(name = "restaurant.published", topic = Topic.CATALOG)
data class RestaurantPublished(
    override val restaurantId: UUID,
    /** The area it is in. */
    val areaId: String,
    /** Its tags. */
    val tagIds: List<UUID>,
    override val meta: EventMeta = EventMeta(),
) : RestaurantEvent
