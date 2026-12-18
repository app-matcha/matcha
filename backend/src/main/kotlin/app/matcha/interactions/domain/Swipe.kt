package app.matcha.interactions.domain

import java.time.Instant
import java.util.UUID

data class Swipe(
    val id: UUID,
    val userId: UUID,
    val restaurantId: UUID,
    val action: SwipeAction,
    val deckId: UUID?,
    val position: Int?,
    val dwellMs: Int?,
    val clientTs: Instant,
    val undoneAt: Instant? = null,
)
