package app.matcha.catalog.api

import app.matcha.catalog.application.AreaView
import app.matcha.catalog.application.CatalogQueries
import app.matcha.catalog.application.DeckView
import app.matcha.catalog.application.RestaurantDetailView
import app.matcha.catalog.application.TagView
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import java.util.UUID

@RestController
class CatalogController(
    private val queries: CatalogQueries,
) {
    @GetMapping("/v1/areas")
    fun areas(
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
    ): List<AreaView> = queries.areas(lat, lng)

    @GetMapping("/v1/tags")
    fun tags(): List<TagView> = queries.tags()

    @GetMapping("/v1/deck")
    fun deck(
        @RequestParam(name = "area_id", required = false) areaId: String?,
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
        @RequestParam(name = "distance_km", required = false) distanceKm: Double?,
        @RequestParam(defaultValue = "20") limit: Int,
    ): DeckView = queries.deck(areaId, lat, lng, distanceKm, limit)

    @GetMapping("/v1/restaurants/{id}")
    fun restaurant(
        @PathVariable id: UUID,
    ): RestaurantDetailView = queries.restaurant(id)
}
