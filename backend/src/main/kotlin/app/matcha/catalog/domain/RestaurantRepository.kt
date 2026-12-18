package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Writes and locks a restaurant itself: its row, status, area and change log. */
interface RestaurantRepository {
    fun insert(restaurant: NewRestaurant)

    fun save(restaurant: Restaurant)

    fun lock(id: UUID): Restaurant?

    /** The restaurant imported from [source] with this id there, locked for update. */
    fun lockBySource(
        source: String,
        externalId: String,
    ): Restaurant?

    fun slugTaken(slug: String): Boolean

    fun setStatus(
        id: UUID,
        status: RestaurantStatus,
        reason: String? = null,
    )

    fun assignArea(id: UUID): String?

    fun recordChange(
        id: UUID,
        source: String,
        fields: List<String>,
    )

    fun markVerified(
        id: UUID,
        at: Instant,
        staleBefore: Instant,
    )

    fun flagUnverifiedSince(cutoff: Instant): Int
}
