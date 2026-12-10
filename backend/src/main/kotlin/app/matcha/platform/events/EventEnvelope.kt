package app.matcha.platform.events

import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import tools.jackson.databind.node.ObjectNode
import java.time.Instant
import java.util.UUID

/** The shared envelope from `contracts/asyncapi.yaml` (`components.schemas.Envelope`). */
data class EventEnvelope(
    val id: UUID,
    val type: String,
    val version: Int,
    val occurredAt: Instant,
    val actorId: UUID?,
    val aggregate: AggregateRef,
    val payload: JsonNode,
) {
    companion object {
        fun typeOf(event: DomainEvent): EventType =
            event.javaClass.getAnnotation(EventType::class.java)
                ?: error("${event.javaClass.name} implements DomainEvent but has no @EventType")

        fun of(
            event: DomainEvent,
            mapper: JsonMapper,
        ): EventEnvelope {
            val type = typeOf(event)
            val payload = mapper.valueToTree<ObjectNode>(event)
            payload.remove("meta")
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
