package app.matcha.interactions.domain

import app.matcha.interactions.TasteSignal
import java.time.Instant
import java.util.UUID

interface InteractionsRepository {
    fun insert(swipe: Swipe): Boolean

    fun lockSwipe(
        id: UUID,
        userId: UUID,
    ): Swipe?

    fun markUndone(
        id: UUID,
        at: Instant,
    )

    fun save(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean

    fun unsave(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean

    fun savedIds(userId: UUID): List<UUID>

    fun reject(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean

    fun signals(userId: UUID): List<TasteSignal>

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

    fun deleteUser(userId: UUID)

    fun mergeUser(
        from: UUID,
        into: UUID,
    )
}
