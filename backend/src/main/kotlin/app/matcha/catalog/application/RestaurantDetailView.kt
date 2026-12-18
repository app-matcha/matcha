package app.matcha.catalog.application

import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import java.util.UUID

data class RestaurantDetailView(
    val id: UUID,
    val slug: String,
    val name: String,
    val cuisineLine: String?,
    val category: String?,
    val priceLevel: Int?,
    val priceRange: String?,
    val area: String?,
    val closesAt: String?,
    val isOpenNow: Boolean?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String>,
    val location: Point?,
    val address: String?,
    val phone: String?,
    val menuUrl: String?,
    val menuPhotoUrls: List<String>,
    val dishes: List<DishView>,
    val hours: List<HoursView>,
    val booking: BookingView?,
    val tasteFit: Int?,
    val summaryReason: MatchReason?,
    val matchReasons: List<MatchReason>,
)
