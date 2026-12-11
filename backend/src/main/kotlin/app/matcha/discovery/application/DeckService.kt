package app.matcha.discovery.application

import app.matcha.catalog.CardQuery
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.interactions.DeckExclusions
import app.matcha.platform.web.BadRequestException
import org.springframework.stereotype.Service
import java.util.UUID

data class DeckView(
    val deckId: UUID,
    val algorithmVersion: String,
    val cards: List<RestaurantCard>,
)

@Service
class DeckService(
    private val restaurants: RestaurantCards,
    private val exclusions: DeckExclusions,
) {
    fun deck(
        userId: UUID,
        areaId: String?,
        lat: Double?,
        lng: Double?,
        distanceKm: Double?,
        limit: Int,
    ): DeckView {
        if ((lat == null) != (lng == null)) throw BadRequestException("invalid_request", "Give both lat and lng, or neither")
        if (lat != null && lat !in -90.0..90.0) throw BadRequestException("invalid_request", "lat must be between -90 and 90")
        if (lng != null && lng !in -180.0..180.0) throw BadRequestException("invalid_request", "lng must be between -180 and 180")
        val near = if (lat != null && lng != null) Point(lat, lng) else null
        if ((areaId == null) == (near == null)) throw BadRequestException("invalid_request", "Give area_id, or lat and lng")
        if (distanceKm != null && (near == null || distanceKm <= 0)) {
            throw BadRequestException("invalid_request", "distance_km needs lat and lng and must be positive")
        }
        if (limit !in 1..MAX_CARDS) throw BadRequestException("invalid_request", "limit must be between 1 and $MAX_CARDS")
        val query = CardQuery(areaId, near, distanceKm?.times(1000), limit, exclusions.hiddenFromDeck(userId))
        return DeckView(UUID.randomUUID(), UNRANKED, restaurants.live(query))
    }

    private companion object {
        const val MAX_CARDS = 50
        const val UNRANKED = "unranked-1"
    }
}
