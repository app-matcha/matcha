package app.matcha.catalog.application

data class AreaView(
    val id: String,
    val name: String,
    val city: String,
    val placeCount: Int,
    val distanceM: Int?,
)
