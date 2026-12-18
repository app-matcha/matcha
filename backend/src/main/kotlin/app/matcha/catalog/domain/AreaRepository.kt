package app.matcha.catalog.domain

/** Keeps the cities and areas places are grouped by. */
interface AreaRepository {
    fun upsertCity(city: City)

    fun upsertArea(area: AreaBoundary): Boolean

    fun assignMissingAreas(): Int

    fun areas(near: GeoPoint?): List<AreaSummary>
}
