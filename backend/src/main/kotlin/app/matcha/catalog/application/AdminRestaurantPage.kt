package app.matcha.catalog.application

data class AdminRestaurantPage(
    val total: Int,
    val items: List<AdminRestaurantRow>,
)
