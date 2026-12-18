package app.matcha.interactions

import java.util.UUID

/** Gives discovery what each person did with places, to learn their taste. */
interface TasteSignals {
    /** [userId]'s likes, skips, saves and rejections that still stand. */
    fun signals(userId: UUID): List<TasteSignal>
}
