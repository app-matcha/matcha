package app.matcha.catalog.domain

import java.time.Instant
import java.util.UUID

data class Restaurant(
    val id: UUID,
    val slug: String,
    val status: RestaurantStatus,
    val name: String,
    val address: String?,
    val phone: String?,
    val website: String?,
    val location: GeoPoint?,
    val areaId: String?,
    val priceLevel: Int?,
    val heroPhotoUrl: String?,
    val bookingUrl: String?,
    val bookingProvider: String?,
    val priceRange: String?,
    val menuUrl: String?,
    val source: String?,
    val externalId: String?,
    val verifiedAt: Instant?,
    val statusReason: String?,
    val publishedAt: Instant?,
) {
    val isAnnounced get() = publishedAt != null && status != RestaurantStatus.CLOSED
}
