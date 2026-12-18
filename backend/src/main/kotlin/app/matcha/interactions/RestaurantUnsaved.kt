package app.matcha.interactions

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person took a place out of Saved. */
@EventType(name = "restaurant.unsaved", topic = Topic.INTERACTIONS)
data class RestaurantUnsaved(
    override val userId: UUID,
    /** The place. */
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
