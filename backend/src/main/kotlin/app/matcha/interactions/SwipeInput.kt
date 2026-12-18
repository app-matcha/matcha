package app.matcha.interactions

import java.time.Instant
import java.util.UUID

/** One swipe as the app sends it; [id] is chosen by the app so a retried batch is recorded once. */
data class SwipeInput(
    /** The swipe. */
    val id: UUID,
    /** The place swiped on. */
    val restaurantId: UUID,
    /** The deck it was in, or null. */
    val deckId: UUID?,
    /** Its position in the deck, from 0, or null. */
    val position: Int?,
    /** `like`, `skip` or `save`. */
    val action: String,
    /** How long the card was shown before the swipe, in milliseconds, or null. */
    val dwellMs: Int?,
    /** When the swipe happened on the device. */
    val clientTs: Instant,
)
