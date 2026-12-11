package app.matcha.discovery.application

import app.matcha.catalog.CardQuery
import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.discovery.DeckServed
import app.matcha.interactions.DeckExclusions
import app.matcha.platform.web.BadRequestException
import com.fasterxml.jackson.annotation.JsonUnwrapped
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

data class DeckCard(
    @get:JsonUnwrapped val card: RestaurantCard,
    val tasteFit: Int?,
    val matchReasons: List<MatchReason>?,
)

data class DeckFilters(
    val prices: Set<Int> = emptySet(),
    val openNow: Boolean = false,
    val lateNight: Boolean = false,
    val dietary: Set<String> = emptySet(),
) {
    fun asMap(): Map<String, Any> =
        buildMap {
            if (prices.isNotEmpty()) put("prices", prices.sorted())
            if (openNow) put("open_now", true)
            if (lateNight) put("late_night", true)
            if (dietary.isNotEmpty()) put("dietary", dietary.sorted())
        }
}

data class DeckView(
    val deckId: UUID,
    val algorithmVersion: String,
    val cards: List<DeckCard>,
)

@Service
@Transactional
class DeckService(
    private val restaurants: RestaurantCards,
    private val exclusions: DeckExclusions,
    private val tastes: TasteService,
    private val events: ApplicationEventPublisher,
) {
    fun deck(
        userId: UUID,
        areaId: String?,
        lat: Double?,
        lng: Double?,
        distanceKm: Double?,
        filters: DeckFilters,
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
        if (filters.prices.any { it !in 1..4 }) throw BadRequestException("invalid_request", "prices must be between 1 and 4")
        val diets =
            filters.dietary.map {
                DIETS[it]
                    ?: throw BadRequestException("invalid_request", "dietary must be vegetarian, vegan or gluten_free")
            }
        val query =
            CardQuery(
                areaId,
                near,
                distanceKm?.times(1000),
                POOL,
                exclusions.hiddenFromDeck(userId),
                filters.prices,
                diets.toSet(),
                filters.openNow,
                filters.lateNight,
            )
        val pool = restaurants.live(query)
        val dietary = filters.dietary.takeIf { it.isNotEmpty() }?.let { MatchReason("dietary", mapOf("diets" to it.sorted())) }
        val traits = restaurants.traits(pool.map { it.id })
        val taste = tastes.taste(userId)
        val ranked =
            pool
                .map { card ->
                    val fit = if (taste.isKnown) taste.fit(traits[card.id]) else null
                    val reasons = fit?.let { taste.reasons(card, traits[card.id]) + listOfNotNull(dietary) }
                    Ranked(DeckCard(card, fit, reasons), traits[card.id]?.cuisines?.firstOrNull())
                }.sortedByDescending { it.card.tasteFit ?: 0 }
        val cards = spread(ranked).take(limit).map { it.card }
        val deck = DeckView(UUID.randomUUID(), if (taste.isKnown) TASTE else UNRANKED, cards)
        events.publishEvent(DeckServed(userId, deck.deckId, areaId, deck.algorithmVersion, cards.map { it.card.id }, filters.asMap()))
        return deck
    }

    private fun spread(ranked: List<Ranked>): List<Ranked> {
        val left = ranked.toMutableList()
        val spread = mutableListOf<Ranked>()
        while (left.isNotEmpty()) {
            val streak =
                spread
                    .takeLast(MAX_SAME_CUISINE)
                    .map { it.cuisine }
                    .distinct()
                    .singleOrNull()
                    ?.takeIf { spread.size >= MAX_SAME_CUISINE }
            val next = left.indexOfFirst { streak == null || it.cuisine != streak }.coerceAtLeast(0)
            spread += left.removeAt(next)
        }
        return spread
    }

    private data class Ranked(
        val card: DeckCard,
        val cuisine: String?,
    )

    private companion object {
        const val MAX_CARDS = 50
        const val POOL = 100
        const val MAX_SAME_CUISINE = 2
        const val UNRANKED = "unranked-1"
        const val TASTE = "taste-1"
        val DIETS = mapOf("vegetarian" to "vegetarian", "vegan" to "vegan", "gluten_free" to "gluten-free")
    }
}
