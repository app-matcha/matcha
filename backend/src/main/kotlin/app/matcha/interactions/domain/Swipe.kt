package app.matcha.interactions.domain

import java.time.Instant
import java.util.UUID

enum class SwipeAction(
    val value: String,
) {
    LIKE("like"),
    SKIP("skip"),
    SAVE("save"),
    ;

    companion object {
        fun fromValue(value: String) = entries.firstOrNull { it.value == value }
    }
}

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
