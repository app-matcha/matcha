package app.matcha.identity

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A guest turned their profile into an account. */
@EventType(name = "user.upgraded", topic = Topic.IDENTITY)
data class UserUpgraded(
    override val userId: UUID,
    /** How they signed up: `apple` or `email`. */
    val method: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
