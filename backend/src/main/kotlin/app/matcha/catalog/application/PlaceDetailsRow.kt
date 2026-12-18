package app.matcha.catalog.application

data class PlaceDetailsRow(
    val source: String,
    val externalId: String,
    val address: String?,
    val phone: String?,
    val price: String?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String> = emptyList(),
    val hours: Map<String, String>,
    val priceRange: String? = null,
    val menuUrl: String? = null,
    val bookingUrl: String? = null,
    val bookingProvider: String? = null,
    val menuPhotoUrls: List<String> = emptyList(),
    val dishes: List<DishPhoto> = emptyList(),
)
