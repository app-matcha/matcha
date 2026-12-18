package app.matcha.interactions.domain

import java.time.Instant
import java.util.UUID

/** The swipes people made on deck cards. */
interface SwipeRepository {
    fun insert(swipe: Swipe): Boolean

    fun lockSwipe(
        id: UUID,
        userId: UUID,
    ): Swipe?

    fun markUndone(
        id: UUID,
        at: Instant,
    )

    fun hiddenFromDeck(
        userId: UUID,
        swipedSince: Instant,
    ): Set<UUID>

    /** Places neither saved nor rejected whose swipes since [swipedSince] are all skips, the last before [skippedBefore]. */
    fun skippedOnly(
        userId: UUID,
        swipedSince: Instant,
        skippedBefore: Instant,
    ): Set<UUID>
}
