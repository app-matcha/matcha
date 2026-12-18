package app.matcha.catalog

import java.util.UUID

data class Point(
    val lat: Double,
    val lng: Double,
)

data class RestaurantCard(
    val id: UUID,
    val slug: String,
    val name: String,
    val cuisineLine: String?,
    val category: String?,
    val priceLevel: Int?,
    val area: String?,
    val distanceM: Int?,
    val closesAt: String?,
    val isOpenNow: Boolean?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String>,
    val location: Point?,
    /** Why the card fits the person; only decks fill it in, everywhere else it is empty. */
    val matchReasons: List<MatchReason> = emptyList(),
)

data class CardQuery(
    val areaId: String?,
    val near: Point?,
    val radiusM: Double?,
    val limit: Int,
    val excluded: Set<UUID>,
    val prices: Set<Int> = emptySet(),
    val dietary: Set<String> = emptySet(),
    val openNow: Boolean = false,
    val lateNight: Boolean = false,
    /** With [areaId]: the places outside that area instead, nearest to it first. */
    val beyondArea: Boolean = false,
    /** When set, only these places can be candidates. */
    val only: Set<UUID>? = null,
)

/** A place that could go in a deck, with only what ranking needs. */
data class CardCandidate(
    val id: UUID,
    /** From the point asked for, or null when an area was asked for. */
    val distanceM: Int?,
    /** How far outside the asked area the place is, or null when it is inside or no area was asked for. */
    val awayM: Int?,
    val isOpenNow: Boolean?,
)

data class RestaurantTraits(
    val cuisines: List<String>,
    val categories: List<String>,
    val priceLevel: Int?,
) {
    val tags get() = cuisines + categories
}

data class MatchReason(
    val kind: String,
    val values: Map<String, Any>,
)

data class CardFit(
    val tasteFit: Int,
    val matchReasons: List<MatchReason>,
)

interface RestaurantFits {
    fun fit(
        userId: UUID,
        card: RestaurantCard,
    ): CardFit?
}

interface RestaurantCards {
    /** Live places matching [query], nearest first, without the cost of loading each card. */
    fun candidates(query: CardQuery): List<CardCandidate>

    /** The cards for [candidates], in their order. A place that is no longer live is left out. */
    fun cards(candidates: List<CardCandidate>): List<RestaurantCard>

    fun live(ids: List<UUID>): List<RestaurantCard>

    fun exists(id: UUID): Boolean

    fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits>

    /** Those of [ids] a curator marked as hot or new. */
    fun highlighted(ids: Collection<UUID>): Set<UUID>
}
