package app.matcha.catalog.domain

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
