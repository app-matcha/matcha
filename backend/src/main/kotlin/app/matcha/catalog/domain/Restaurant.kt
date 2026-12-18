package app.matcha.catalog.domain

import java.time.Instant
import java.util.UUID

enum class RestaurantStatus(
    val value: String,
) {
    DRAFT("draft"),
    LIVE("live"),
    PAUSED("paused"),
    CLOSED("closed"),
    ;

    companion object {
        fun fromValue(value: String) = entries.first { it.value == value }
    }
}

data class GeoPoint(
    val lat: Double,
    val lng: Double,
)

enum class TagKind(
    val value: String,
) {
    CUISINE("cuisine"),
    CATEGORY("category"),
    VIBE("vibe"),
    DIETARY("dietary"),
    OCCASION("occasion"),
    REVIEW("review"),
    ;

    companion object {
        fun fromValue(value: String) = entries.first { it.value == value }
    }
}

data class Tag(
    val id: UUID,
    val kind: TagKind,
    val slug: String,
    val label: String,
)

data class Dish(
    val name: String,
    val priceCents: Int?,
    val photoUrl: String?,
)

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

data class RestaurantInfo(
    val address: String?,
    val phone: String?,
    val website: String?,
    val priceLevel: Int?,
)

data class RestaurantDetails(
    val restaurant: Restaurant,
    val areaName: String?,
    val timezone: String?,
    val tags: List<Tag>,
    val hours: OpeningHours,
    val photoUrls: List<String>,
    val menuPhotoUrls: List<String>,
    val dishes: List<Dish>,
)

data class AreaSummary(
    val id: String,
    val name: String,
    val city: String,
    val placeCount: Int,
    val distanceM: Int?,
)

data class City(
    val id: String,
    val name: String,
    val countryCode: String,
    val timezone: String,
)

data class AreaBoundary(
    val id: String,
    val cityId: String,
    val name: String,
    val code: String?,
    val geoJson: String,
)
