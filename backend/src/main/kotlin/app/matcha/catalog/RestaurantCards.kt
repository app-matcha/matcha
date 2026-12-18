package app.matcha.catalog

import java.util.UUID

/** Reads restaurants as cards for the modules that show them. */
interface RestaurantCards {
    /** Live places matching [query], nearest first, without the cost of loading each card. */
    fun candidates(query: CardQuery): List<CardCandidate>

    /** The cards for [candidates], in their order. A place that is no longer live is left out. */
    fun cards(candidates: List<CardCandidate>): List<RestaurantCard>

    /** The cards of those of [ids] that are live, in the order of [ids]. */
    fun live(ids: List<UUID>): List<RestaurantCard>

    /** Whether a restaurant with [id] exists, whatever its status. */
    fun exists(id: UUID): Boolean

    /** The traits taste is measured on, for each of [ids] that exists. */
    fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits>

    /** Those of [ids] a curator marked as hot or new. */
    fun highlighted(ids: Collection<UUID>): Set<UUID>
}
