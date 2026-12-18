package app.matcha.lists.domain

import java.util.UUID

data class ListItem(
    val position: Int,
    val restaurantId: UUID?,
    /** The restaurant's slug as the list file names it. */
    val restaurantRef: String,
    val placeId: String?,
    val name: String,
    val tag: String?,
    val blurb: String,
    val orderLine: String?,
    val layout: ItemLayout,
    val photos: List<Int>,
)
