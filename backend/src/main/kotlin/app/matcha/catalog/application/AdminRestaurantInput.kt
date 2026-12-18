package app.matcha.catalog.application

import app.matcha.catalog.Point

/** Everything a curator can change on a place. The whole set is sent; what did not change is left alone. */
data class AdminRestaurantInput(
    val name: String,
    val address: String? = null,
    val phone: String? = null,
    val website: String? = null,
    val location: Point? = null,
    val priceLevel: Int? = null,
    val priceRange: String? = null,
    val menuUrl: String? = null,
    val bookingUrl: String? = null,
    val heroPhotoUrl: String? = null,
    val photos: List<String> = emptyList(),
    val menuPhotos: List<String> = emptyList(),
    val dishes: List<AdminDish> = emptyList(),
    val tags: List<String> = emptyList(),
    val hours: List<AdminHours> = emptyList(),
    val highlight: String? = null,
)
