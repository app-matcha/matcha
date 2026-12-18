package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Reads restaurants in any status, without locking them. */
interface RestaurantFinder {
    fun details(id: UUID): RestaurantDetails?

    fun exists(id: UUID): Boolean

    fun idBySlug(slug: String): UUID?

    /** The restaurant imported from [source] with this id there, such as a Google place id. */
    fun findBySource(
        source: String,
        externalId: String,
    ): Restaurant?

    fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits>

    /** Places in any status whose name or slug contains [text], newest change first, and how many there are. */
    fun browse(
        text: String?,
        status: RestaurantStatus?,
        limit: Int,
        offset: Int,
    ): Pair<Int, List<UUID>>
}
