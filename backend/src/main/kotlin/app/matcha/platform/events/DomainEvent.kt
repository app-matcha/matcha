package app.matcha.platform.events

import java.time.Instant
import java.util.UUID

interface DomainEvent {
    val meta: EventMeta

    fun aggregate(): AggregateRef

    fun messageKey(): String

    fun payloadExcludes(): Set<String> = emptySet()
}

data class EventMeta(
    val id: UUID = UUID.randomUUID(),
    val occurredAt: Instant = Instant.now(),
    val actorId: UUID? = null,
)

data class AggregateRef(
    val type: String,
    val id: String,
)

@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
annotation class EventType(
    val name: String,
    val topic: Topic,
    val version: Int = 1,
)
