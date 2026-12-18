package app.matcha.identity

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import java.util.UUID

/** An event about one person, keyed by them on the identity topic. */
sealed interface UserEvent : DomainEvent {
    /** The person. */
    val userId: UUID

    override fun aggregate() = AggregateRef(type = "user", id = userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}
