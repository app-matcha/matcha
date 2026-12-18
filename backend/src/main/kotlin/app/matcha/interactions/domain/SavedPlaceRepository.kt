package app.matcha.interactions.domain

import java.util.UUID

/** The places people saved, and the recommendations they turned down. */
interface SavedPlaceRepository {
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
}
