package app.matcha.catalog.api

import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.application.AreaView
import app.matcha.catalog.application.CatalogQueries
import app.matcha.catalog.application.ExploreQueries
import app.matcha.catalog.application.ExploreView
import app.matcha.catalog.application.RestaurantDetailQuery
import app.matcha.catalog.application.RestaurantDetailView
import app.matcha.catalog.application.TagView
import app.matcha.platform.security.CurrentUser
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import java.util.UUID

@RestController
class CatalogController(
    private val queries: CatalogQueries,
    private val explore: ExploreQueries,
    private val details: RestaurantDetailQuery,
) {
    @GetMapping("/v1/areas")
    fun areas(
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
    ): List<AreaView> = queries.areas(lat, lng)

    @GetMapping("/v1/tags")
    fun tags(): List<TagView> = queries.tags()

    @GetMapping("/v1/explore")
    fun explore(
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
    ): ExploreView = explore.explore(lat, lng)

    @GetMapping("/v1/search")
    fun search(
        @RequestParam q: String,
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
        @RequestParam(defaultValue = "20") limit: Int,
    ): List<RestaurantCard> = explore.search(q = q, lat = lat, lng = lng, limit = limit)

    @GetMapping("/v1/restaurants/{id}")
    fun restaurant(
        user: CurrentUser,
        @PathVariable id: UUID,
    ): RestaurantDetailView = details.restaurant(user.id, id)
}
