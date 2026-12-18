package app.matcha.interactions

import java.util.UUID

/** One thing a person did with a place, for taste to learn from. */
data class TasteSignal(
    /** The place. */
    val restaurantId: UUID,
    /** What they did. */
    val signal: Signal,
)
