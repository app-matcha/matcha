package app.matcha.discovery.application

/** What a deck is asked for: an area or a point (with an optional radius), the filters and how many cards. */
data class DeckRequest(
    val areaId: String?,
    val lat: Double?,
    val lng: Double?,
    val distanceKm: Double?,
    val filters: DeckFilters,
    val limit: Int,
)
