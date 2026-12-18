package app.matcha.platform.events

/** An event a module publishes; the outbox sends it to Kafka in an [EventEnvelope]. */
interface DomainEvent {
    /** Its id, time and actor. */
    val meta: EventMeta

    /** The thing the event is about. */
    fun aggregate(): AggregateRef

    /** The Kafka key, so events about one thing stay in order. */
    fun messageKey(): String

    /** Payload fields left out because the envelope already carries them. */
    fun payloadExcludes(): Set<String> = emptySet()
}
