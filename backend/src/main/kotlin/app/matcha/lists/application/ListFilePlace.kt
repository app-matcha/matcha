package app.matcha.lists.application

data class ListFilePlace(
    val restaurant: String?,
    val placeId: String?,
    val name: String?,
    val tag: String?,
    val layout: String?,
    val blurb: String?,
    val order: String?,
    val photos: List<Int>,
)
