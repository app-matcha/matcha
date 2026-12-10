package app.matcha.identity

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

sealed interface UserEvent : DomainEvent {
    val userId: UUID

    override fun aggregate() = AggregateRef("user", userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}

@EventType(name = "user.onboarded", topic = Topic.IDENTITY)
data class UserOnboarded(
    override val userId: UUID,
    val isGuest: Boolean,
    val homeAreaId: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent

@EventType(name = "user.upgraded", topic = Topic.IDENTITY)
data class UserUpgraded(
    override val userId: UUID,
    val method: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent

@EventType(name = "user.merged", topic = Topic.IDENTITY)
data class UserMerged(
    override val userId: UUID,
    val fromUserId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent

@EventType(name = "preferences.updated", topic = Topic.IDENTITY)
data class PreferencesUpdated(
    override val userId: UUID,
    val cravings: List<String>,
    val dietary: List<String>,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent

@EventType(name = "user.deleted", topic = Topic.IDENTITY)
data class UserDeleted(
    override val userId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
