package app.matcha.discovery.application

import app.matcha.catalog.RestaurantCard
import com.fasterxml.jackson.annotation.JsonUnwrapped

data class DeckCard(
    @get:JsonUnwrapped val card: RestaurantCard,
    val tasteFit: Int?,
    val tier: String,
)
