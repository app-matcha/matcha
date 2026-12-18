package app.matcha.interactions

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person rewound a swipe. */
@EventType(name = "swipe.undone", topic = Topic.INTERACTIONS)
data class SwipeUndone(
    override val userId: UUID,
    /** The swipe. */
    val swipeId: UUID,
    /** The place it was on. */
    val restaurantId: UUID,
    /** What the swipe had been: `like`, `skip` or `save`. */
    val action: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
