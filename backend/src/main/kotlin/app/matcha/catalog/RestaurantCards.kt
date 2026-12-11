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
    fun live(query: CardQuery): List<RestaurantCard>

    fun live(ids: List<UUID>): List<RestaurantCard>

    fun exists(id: UUID): Boolean

    fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits>
}
