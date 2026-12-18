package app.matcha.catalog.domain

data class AreaSummary(
    val id: String,
    val name: String,
    val city: String,
    val placeCount: Int,
    val distanceM: Int?,
)
