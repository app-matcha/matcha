package app.matcha.catalog.application

import app.matcha.catalog.RestaurantCard

data class ExploreView(
    val hot: List<RestaurantCard>,
    val new: List<RestaurantCard>,
)
