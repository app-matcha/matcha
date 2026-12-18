package app.matcha.catalog.application

import app.matcha.catalog.Point
import java.time.Instant
import java.util.UUID

data class AdminRestaurantView(
    val id: UUID,
    val slug: String,
    val status: String,
    val statusReason: String?,
    val name: String,
    val address: String?,
    val phone: String?,
    val website: String?,
    val location: Point?,
    val areaId: String?,
    val areaName: String?,
    val priceLevel: Int?,
    val priceRange: String?,
    val menuUrl: String?,
    val bookingUrl: String?,
    val bookingProvider: String?,
    val heroPhotoUrl: String?,
    val photos: List<String>,
    val menuPhotos: List<String>,
    val dishes: List<AdminDish>,
    val tags: List<String>,
    val hours: List<AdminHours>,
    val highlight: String?,
    val missing: List<String>,
    val source: String?,
    val externalId: String?,
    val publishedAt: Instant?,
    val verifiedAt: Instant?,
)
