package app.matcha.discovery.api

import app.matcha.discovery.application.DeckService
import app.matcha.discovery.application.DeckView
import app.matcha.platform.security.CurrentUser
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

@RestController
class DeckController(
    private val decks: DeckService,
) {
    @GetMapping("/v1/deck")
    fun deck(
        user: CurrentUser,
        @RequestParam(name = "area_id", required = false) areaId: String?,
        @RequestParam(required = false) lat: Double?,
        @RequestParam(required = false) lng: Double?,
        @RequestParam(name = "distance_km", required = false) distanceKm: Double?,
        @RequestParam(defaultValue = "20") limit: Int,
    ): DeckView = decks.deck(user.id, areaId, lat, lng, distanceKm, limit)
}
