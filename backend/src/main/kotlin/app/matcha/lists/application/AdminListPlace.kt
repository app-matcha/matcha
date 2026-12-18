package app.matcha.lists.application

import java.util.UUID

data class AdminListPlace(
    val restaurant: String,
    val placeId: String?,
    val name: String,
    val tag: String?,
    val layout: String,
    val blurb: String,
    val order: String?,
    val photos: List<Int>,
    /** The catalog place it points at, or null when it is not in the catalog. */
    val restaurantId: UUID?,
    val restaurantStatus: String?,
    /** The place's photos by number: the first is photo 1. */
    val photoUrls: List<String>,
)
