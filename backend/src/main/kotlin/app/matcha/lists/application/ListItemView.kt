package app.matcha.lists.application

import app.matcha.catalog.RestaurantCard

data class ListItemView(
    val position: Int,
    val tag: String?,
    val blurb: String,
    val order: String?,
    val layout: String,
    val photoUrls: List<String>,
    val restaurant: RestaurantCard,
)
