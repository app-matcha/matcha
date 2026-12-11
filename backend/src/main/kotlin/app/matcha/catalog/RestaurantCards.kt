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
)

interface RestaurantCards {
    fun live(query: CardQuery): List<RestaurantCard>

    fun live(ids: List<UUID>): List<RestaurantCard>

    fun exists(id: UUID): Boolean
}
