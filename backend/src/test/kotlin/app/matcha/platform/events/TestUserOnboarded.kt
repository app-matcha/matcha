package app.matcha.platform.events

import java.util.UUID

@EventType(name = "user.onboarded", topic = Topic.IDENTITY)
data class TestUserOnboarded(
    val userId: UUID,
    val isGuest: Boolean,
    val homeAreaId: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DomainEvent {
    override fun aggregate() = AggregateRef(type = "user", id = userId.toString())

    override fun messageKey() = userId.toString()
}
