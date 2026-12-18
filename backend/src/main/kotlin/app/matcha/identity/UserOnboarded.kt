package app.matcha.identity

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person finished onboarding. */
@EventType(name = "user.onboarded", topic = Topic.IDENTITY)
data class UserOnboarded(
    override val userId: UUID,
    /** Whether they did it as a guest. */
    val isGuest: Boolean,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
