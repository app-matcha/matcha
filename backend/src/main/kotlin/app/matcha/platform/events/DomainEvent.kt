package app.matcha.platform.events

import java.time.Instant
import java.util.UUID

/**
 * A fact a module announces after a state change. Publish it with
 * `ApplicationEventPublisher.publishEvent` inside the transaction that made the
 * change: Spring Modulith stores it in the outbox in that transaction and sends
 * it to Kafka after commit.
 *
 * Every property except [meta] becomes the envelope payload, so a payload holds
 * ids and facts only, never personal data (constitution principle IV). The type
 * name, version and topic come from [EventType].
 */
interface DomainEvent {
    val meta: EventMeta

    /** The entity this event is about, written to the envelope's `aggregate`. */
    fun aggregate(): AggregateRef

    /** The Kafka message key: user id, group id, restaurant id or place id, as the topic says. */
    fun messageKey(): String
}

/** Envelope fields fixed when the event is created, so a retried send keeps the same id. */
data class EventMeta(
    val id: UUID = UUID.randomUUID(),
    val occurredAt: Instant = Instant.now(),
    val actorId: UUID? = null,
)

data class AggregateRef(
    val type: String,
    val id: String,
)

/** Names the event as `contracts/asyncapi.yaml` does, for example `user.onboarded`. */
@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
annotation class EventType(
    val name: String,
    val topic: Topic,
    val version: Int = 1,
)
