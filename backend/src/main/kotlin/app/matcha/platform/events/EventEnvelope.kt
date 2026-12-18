package app.matcha.platform.events

import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import tools.jackson.databind.node.ObjectNode
import java.time.Instant
import java.util.UUID

/** The shared shape every event has on Kafka, as contracts/events describes it. */
data class EventEnvelope(
    /** The event id, which consumers use to drop duplicates. */
    val id: UUID,
    /** The event type, such as `user.onboarded`. */
    val type: String,
    /** The version of the payload shape. */
    val version: Int,
    /** When it happened. */
    val occurredAt: Instant,
    /** Who caused it, or null for the system. */
    val actorId: UUID?,
    /** The thing it is about. */
    val aggregate: AggregateRef,
    /** The event's own fields. */
    val payload: JsonNode,
) {
    /** Builds envelopes from events. */
    companion object {
        /** The [EventType] on the class of [event]. */
        fun typeOf(event: DomainEvent): EventType =
            event.javaClass.getAnnotation(EventType::class.java)
                ?: error("${event.javaClass.name} implements DomainEvent but has no @EventType")

        /** Wraps [event] in its envelope. */
        fun wrap(
            event: DomainEvent,
            mapper: JsonMapper,
        ): EventEnvelope {
            val type = typeOf(event)
            val payload = mapper.valueToTree<ObjectNode>(event)
            payload.remove("meta")
            event.payloadExcludes().forEach(payload::remove)
            return EventEnvelope(
                id = event.meta.id,
                type = type.name,
                version = type.version,
                occurredAt = event.meta.occurredAt,
                actorId = event.meta.actorId,
                aggregate = event.aggregate(),
                payload = payload,
            )
        }
    }
}
