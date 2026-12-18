package app.matcha.discovery

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import java.util.UUID

/** An event about what one person was shown, keyed by them on the discovery topic. */
sealed interface DiscoveryEvent : DomainEvent {
    /** The person. */
    val userId: UUID

    override fun aggregate() = AggregateRef(type = "user", id = userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}
