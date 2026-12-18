package app.matcha.interactions

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person said a recommended place is not for them. */
@EventType(name = "recommendation.rejected", topic = Topic.INTERACTIONS)
data class RecommendationRejected(
    override val userId: UUID,
    /** The place. */
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
