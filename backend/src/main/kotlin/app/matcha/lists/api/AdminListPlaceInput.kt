package app.matcha.lists.api

data class AdminListPlaceInput(
    val restaurant: String? = null,
    val placeId: String? = null,
    val name: String? = null,
    val tag: String? = null,
    val layout: String? = null,
    val blurb: String? = null,
    val order: String? = null,
    val photos: List<Int> = emptyList(),
)
