package app.matcha.catalog.domain

data class CityAreas(
    val city: City,
    val areas: List<AreaBoundary>,
)
