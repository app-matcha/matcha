package app.matcha.catalog.domain

data class CityAreas(
    val city: City,
    val areas: List<AreaBoundary>,
)

interface AreaSource {
    fun load(): List<CityAreas>
}
