package app.matcha.catalog.domain

data class AreaBoundary(
    val id: String,
    val cityId: String,
    val name: String,
    val code: String?,
    val geoJson: String,
)
