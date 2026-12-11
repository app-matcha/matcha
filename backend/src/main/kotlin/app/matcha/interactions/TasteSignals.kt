package app.matcha.interactions

import java.util.UUID

enum class Signal {
    LIKE,
    SAVE,
    SKIP,
    REJECT,
}

data class TasteSignal(
    val restaurantId: UUID,
    val signal: Signal,
)

interface TasteSignals {
    fun signals(userId: UUID): List<TasteSignal>
}
