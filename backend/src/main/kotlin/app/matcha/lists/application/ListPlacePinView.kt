package app.matcha.lists.application

import app.matcha.catalog.Point
import java.util.UUID

data class ListPlacePinView(
    val restaurantId: UUID,
    val location: Point?,
)
