package app.matcha.interactions

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person saved a place. */
@EventType(name = "restaurant.saved", topic = Topic.INTERACTIONS)
data class RestaurantSaved(
    override val userId: UUID,
    /** The place. */
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
