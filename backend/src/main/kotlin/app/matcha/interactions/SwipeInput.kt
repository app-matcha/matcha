package app.matcha.interactions

import java.time.Instant
import java.util.UUID

/** One swipe as the app sends it; [id] is chosen by the app so a retried batch is recorded once. */
data class SwipeInput(
    val id: UUID,
    val restaurantId: UUID,
    val deckId: UUID?,
    val position: Int?,
    val action: String,
    val dwellMs: Int?,
    val clientTs: Instant,
)
