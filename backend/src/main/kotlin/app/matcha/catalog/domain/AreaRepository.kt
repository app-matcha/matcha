package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Keeps the cities and areas places are grouped by. */
interface AreaRepository {
    fun upsertCity(city: City)

    fun upsertArea(area: AreaBoundary): Boolean

    fun assignMissingAreas(): Int

    fun areas(near: GeoPoint?): List<AreaSummary>
}
