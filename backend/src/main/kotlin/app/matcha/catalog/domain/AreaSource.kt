package app.matcha.catalog.domain

interface AreaSource {
    fun load(): List<CityAreas>
}
