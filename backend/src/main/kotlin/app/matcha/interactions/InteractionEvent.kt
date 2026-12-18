package app.matcha.interactions

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import java.util.UUID

/** An event about what one person did with a place, keyed by them on the interactions topic. */
sealed interface InteractionEvent : DomainEvent {
    /** The person. */
    val userId: UUID

    override fun aggregate() = AggregateRef(type = "user", id = userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}
