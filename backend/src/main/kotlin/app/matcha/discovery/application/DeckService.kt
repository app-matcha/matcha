package app.matcha.discovery.application

import app.matcha.catalog.CardCandidate
import app.matcha.catalog.CardQuery
import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.pointOf
import app.matcha.discovery.DeckServed
import app.matcha.discovery.domain.DeckScore
import app.matcha.discovery.domain.Taste
import app.matcha.interactions.DeckExclusions
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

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
        request: DeckRequest,
    ): DeckView {
        val areaId = request.areaId
        val filters = request.filters
        val near = pointOf(lat = request.lat, lng = request.lng)
        val diets = checkedDiets(request = request, near = near)
        val taste = tastes.taste(userId)
        val asked =
            CardQuery(
                areaId = areaId,
                near = near,
                radiusM = request.distanceKm?.times(METERS_PER_KM),
                limit = POOL,
                excluded = exclusions.hiddenFromDeck(userId),
                prices = filters.prices,
                dietary = diets,
                isOpenNow = filters.isOpenNow,
                isLateNight = filters.isLateNight,
            )
        val top = topRanked(userId = userId, areaId = areaId, asked = asked, taste = taste, limit = request.limit)
        val loaded = restaurants.cards(top.map { it.candidate }).associateBy { it.id }
        val dietary =
            filters.dietary.takeIf { it.isNotEmpty() }?.let { names ->
                MatchReason(
                    kind = "dietary",
                    values = mapOf("diets" to names.sorted()),
                )
            }
        val cards =
            top.filter { it.candidate.id in loaded }.map { ranked ->
                val card = loaded.getValue(ranked.candidate.id)
                val reasons = if (ranked.fit == null) emptyList() else taste.reasons(card, ranked.traits) + listOfNotNull(dietary)
                DeckCard(card = card.copy(matchReasons = reasons), tasteFit = ranked.fit, tier = ranked.tier.value)
            }
        val deck = DeckView(deckId = UUID.randomUUID(), algorithmVersion = if (taste.isKnown) TASTE else NEAREST, cards = cards)
        events
            .publishEvent(
                DeckServed(
                    userId = userId,
                    deckId = deck.deckId,
                    areaId = areaId,
                    algorithmVersion = deck.algorithmVersion,
                    restaurantIds = cards.map { it.card.id },
                    filters = filters.toEventFilters(),
                ),
            )
        return deck
    }

    private fun checkedDiets(
        request: DeckRequest,
        near: Point?,
    ): Set<String> {
        val distanceKm = request.distanceKm
        val hasArea = request.areaId != null
        val hasLocation = near != null
        requireValidRequest(hasArea != hasLocation) { "Give area_id, or lat and lng" }
        requireValidRequest(distanceKm == null || (near != null && distanceKm > 0)) {
            "distance_km needs lat and lng and must be positive"
        }
        requireValidRequest(request.limit in 1..MAX_CARDS) { "limit must be between 1 and $MAX_CARDS" }
        requireValidRequest(request.filters.prices.all { it in 1..MAX_PRICE }) { "prices must be between 1 and $MAX_PRICE" }
        return request.filters.dietary
            .map { DIETS[it] ?: throw InvalidRequestException("dietary must be vegetarian, vegan or gluten_free") }
            .toSet()
    }

    private fun topRanked(
        userId: UUID,
        areaId: String?,
        asked: CardQuery,
        taste: Taste,
        limit: Int,
    ): List<Ranked> {
        val reaches = if (areaId == null) listOf(asked) else listOf(asked, asked.copy(isBeyondArea = true))
        val fresh = rankedUntilFound(reaches = reaches, wanted = limit, taste = taste, secondLook = false)
        val again = if (fresh.size < limit) exclusions.secondLooks(userId) else emptySet()
        val seen =
            if (again.isEmpty()) {
                emptyList()
            } else {
                val secondLooks = reaches.map { it.copy(excluded = emptySet(), only = again) }
                rankedUntilFound(reaches = secondLooks, wanted = limit - fresh.size, taste = taste, secondLook = true)
            }
        return (fresh + seen).take(limit)
    }

    private fun rankedUntilFound(
        reaches: List<CardQuery>,
        wanted: Int,
        taste: Taste,
        secondLook: Boolean,
    ): List<Ranked> {
        val found = mutableListOf<Ranked>()
        for (reach in reaches) {
            if (found.size >= wanted) break
            found +=
                ranked(
                    candidates = restaurants.candidates(reach),
                    taste = taste,
                    isBeyondArea = reach.isBeyondArea,
                    secondLook = secondLook,
                )
        }
        return found
    }

    private fun ranked(
        candidates: List<CardCandidate>,
        taste: Taste,
        isBeyondArea: Boolean,
        secondLook: Boolean,
    ): List<Ranked> {
        val traits = restaurants.traits(candidates.map { it.id })
        // NOTE: until we know a user's taste, the places a curator marked hot or new lead the deck. The card never says so.
        val leading = if (taste.isKnown || secondLook) emptySet() else restaurants.highlighted(candidates.map { it.id })
        val (first, rest) =
            candidates
                .map { candidate ->
                    rank(candidate = candidate, taste = taste, traits = traits, isBeyondArea = isBeyondArea, secondLook = secondLook)
                }.partition { it.candidate.id in leading }
        return byTier(first) + byTier(rest)
    }

    private fun rank(
        candidate: CardCandidate,
        taste: Taste,
        traits: Map<UUID, RestaurantTraits>,
        isBeyondArea: Boolean,
        secondLook: Boolean,
    ): Ranked {
        val fit = if (taste.isKnown) taste.fit(traits[candidate.id]) else null
        val distanceM = candidate.distanceM ?: 0
        val tier =
            when {
                secondLook -> Tier.SECOND_LOOK
                isBeyondArea || distanceM > NEARBY_M -> Tier.FURTHER
                else -> Tier.NEARBY
            }
        val score = DeckScore.score(tasteFit = fit, distanceM = candidate.distanceM ?: candidate.awayM, isOpenNow = candidate.isOpenNow)
        return Ranked(candidate = candidate, fit = fit, traits = traits[candidate.id], tier = tier, score = score)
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
        val cuisine get() = traits?.run { cuisines.firstOrNull() }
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
        const val MAX_PRICE = 4
        const val POOL = 300
        const val MAX_SAME_CUISINE = 2
        const val NEARBY_M = 2000
        const val METERS_PER_KM = 1000
        const val NEAREST = "nearest-2"
        const val TASTE = "taste-2"
        val DIETS = mapOf("vegetarian" to "vegetarian", "vegan" to "vegan", "gluten_free" to "gluten-free")
    }
}
