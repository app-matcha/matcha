package app.matcha.identity

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A guest signed in to an existing account, so their activity moves to it. */
@EventType(name = "user.merged", topic = Topic.IDENTITY)
data class UserMerged(
    override val userId: UUID,
    /** The guest whose activity moves to [userId]. */
    val fromUserId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
