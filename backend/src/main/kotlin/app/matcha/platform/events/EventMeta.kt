package app.matcha.platform.events

import java.time.Instant
import java.util.UUID

/** What every event carries besides its own fields. */
data class EventMeta(
    /** The event id. */
    val id: UUID = UUID.randomUUID(),
    /** When it happened. */
    val occurredAt: Instant = Instant.now(),
    /** Who caused it, or null for the system. */
    val actorId: UUID? = null,
)
