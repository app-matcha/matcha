package app.matcha.interactions.domain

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

    fun hiddenFromDeck(
        userId: UUID,
        swipedSince: Instant,
    ): Set<UUID>

    fun deleteUser(userId: UUID)

    fun mergeUser(
        from: UUID,
        into: UUID,
    )
}
