package app.matcha.discovery.application

import app.matcha.catalog.CardCandidate
import app.matcha.catalog.CardQuery
import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantTraits
import app.matcha.discovery.DeckServed
import app.matcha.discovery.domain.DeckScore
import app.matcha.discovery.domain.Taste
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
    val tier: String,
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
        val taste = tastes.taste(userId)
        val asked =
            CardQuery(
                areaId,
                near,
                distanceKm?.times(METERS_PER_KM),
                POOL,
                exclusions.hiddenFromDeck(userId),
                filters.prices,
                diets.toSet(),
                filters.openNow,
                filters.lateNight,
            )
        val reaches = if (areaId == null) listOf(asked) else listOf(asked, asked.copy(beyondArea = true))
        val fresh = fill(reaches, limit, taste, secondLook = false)
        val again = if (fresh.size < limit) exclusions.secondLooks(userId) else emptySet()
        val seen =
            if (again.isEmpty()) {
                emptyList()
            } else {
                fill(reaches.map { it.copy(excluded = emptySet(), only = again) }, limit - fresh.size, taste, secondLook = true)
            }
        val top = (fresh + seen).take(limit)
        val loaded = restaurants.cards(top.map { it.candidate }).associateBy { it.id }
        val dietary = filters.dietary.takeIf { it.isNotEmpty() }?.let { MatchReason("dietary", mapOf("diets" to it.sorted())) }
        val cards =
            top.mapNotNull { ranked ->
                loaded[ranked.candidate.id]?.let { card ->
                    val reasons = ranked.fit?.let { taste.reasons(card, ranked.traits) + listOfNotNull(dietary) }
                    DeckCard(card, ranked.fit, reasons, ranked.tier.value)
                }
            }
        val deck = DeckView(UUID.randomUUID(), if (taste.isKnown) TASTE else NEAREST, cards)
        events.publishEvent(DeckServed(userId, deck.deckId, areaId, deck.algorithmVersion, cards.map { it.card.id }, filters.asMap()))
        return deck
    }

    /** Ranked candidates from each reach in turn, stopping once [wanted] are found. */
    private fun fill(
        reaches: List<CardQuery>,
        wanted: Int,
        taste: Taste,
        secondLook: Boolean,
    ): List<Ranked> {
        val found = mutableListOf<Ranked>()
        for (reach in reaches) {
            if (found.size >= wanted) break
            found += ranked(restaurants.candidates(reach), taste, reach.beyondArea, secondLook)
        }
        return found
    }

    private fun ranked(
        candidates: List<CardCandidate>,
        taste: Taste,
        beyondArea: Boolean,
        secondLook: Boolean,
    ): List<Ranked> {
        val traits = restaurants.traits(candidates.map { it.id })
        // NOTE: until we know a user's taste, the places a curator marked hot or new lead the deck. The card never says so.
        val leading = if (taste.isKnown || secondLook) emptySet() else restaurants.highlighted(candidates.map { it.id })
        val (first, rest) =
            candidates
                .map { candidate -> rank(candidate, taste, traits, beyondArea, secondLook) }
                .partition { it.candidate.id in leading }
        return byTier(first) + byTier(rest)
    }

    private fun rank(
        candidate: CardCandidate,
        taste: Taste,
        traits: Map<UUID, RestaurantTraits>,
        beyondArea: Boolean,
        secondLook: Boolean,
    ): Ranked {
        val fit = if (taste.isKnown) taste.fit(traits[candidate.id]) else null
        val tier =
            when {
                secondLook -> Tier.SECOND_LOOK
                beyondArea || (candidate.distanceM ?: 0) > NEARBY_M -> Tier.FURTHER
                else -> Tier.NEARBY
            }
        val score = DeckScore.of(fit, candidate.distanceM ?: candidate.awayM, candidate.isOpenNow)
        return Ranked(candidate, fit, traits[candidate.id], tier, score)
    }

    private fun byTier(ranked: List<Ranked>): List<Ranked> =
        ranked
            .groupBy { it.tier }
            .toSortedMap()
            .values
            .flatMap { cards -> spread(cards.sortedByDescending { it.score }) }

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
        val candidate: CardCandidate,
        val fit: Int?,
        val traits: RestaurantTraits?,
        val tier: Tier,
        val score: Double,
    ) {
        val cuisine get() = traits?.cuisines?.firstOrNull()
    }

    private enum class Tier(
        val value: String,
    ) {
        NEARBY("nearby"),
        FURTHER("further"),
        SECOND_LOOK("second_look"),
    }

    private companion object {
        const val MAX_CARDS = 50
        const val POOL = 300
        const val MAX_SAME_CUISINE = 2
        const val NEARBY_M = 2000
        const val METERS_PER_KM = 1000
        const val NEAREST = "nearest-2"
        const val TASTE = "taste-2"
        val DIETS = mapOf("vegetarian" to "vegetarian", "vegan" to "vegan", "gluten_free" to "gluten-free")
    }
}
