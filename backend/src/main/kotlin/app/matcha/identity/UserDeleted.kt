package app.matcha.identity

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person deleted their account, so every module forgets them. */
@EventType(name = "user.deleted", topic = Topic.IDENTITY)
data class UserDeleted(
    override val userId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
