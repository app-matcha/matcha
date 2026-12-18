package app.matcha.catalog.application

import app.matcha.catalog.CardQuery
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.domain.DeckRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.HighlightRepository
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.pointOf
import app.matcha.platform.errors.requireValidRequest
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock

/** What the app browses: the Explore shelves and search. */
@Service
@Transactional(readOnly = true)
class ExploreQueries(
    private val highlights: HighlightRepository,
    private val decks: DeckRepository,
    private val finder: RestaurantFinder,
    private val cards: RestaurantCards,
    private val clock: Clock,
) {
    /** The live places a curator marked hot or new, nearest to [lat] and [lng] first when given. */
    fun explore(
        lat: Double?,
        lng: Double?,
    ): ExploreView {
        val near = pointOf(lat, lng)
        return ExploreView(hot = shelf(Highlight.HOT, near), new = shelf(Highlight.NEW, near))
    }

    private fun shelf(
        kind: Highlight,
        near: Point?,
    ): List<RestaurantCard> {
        val ids = highlights.highlighted(kind)
        if (ids.isEmpty()) return emptyList()
        return cards.cards(
            cards.candidates(CardQuery(areaId = null, near = near, radiusM = null, limit = ids.size, excluded = emptySet(), only = ids)),
        )
    }

    /** Live places whose name, cuisine or category contains [q], nearest first when a location is given. */
    fun search(
        q: String,
        lat: Double?,
        lng: Double?,
        limit: Int,
    ): List<RestaurantCard> {
        val text = q.trim()
        requireValidRequest(text.length >= MIN_SEARCH_LENGTH) { "q needs at least $MIN_SEARCH_LENGTH characters" }
        requireValidRequest(limit in 1..MAX_SEARCH_LIMIT) { "limit must be between 1 and $MAX_SEARCH_LIMIT" }
        val near = pointOf(lat, lng)?.let { GeoPoint(lat = it.lat, lng = it.lng) }
        return decks.search(text, near, limit).mapNotNull { finder.details(it.id)?.ifLive()?.card(it.distanceM, clock.instant()) }
    }

    private companion object {
        const val MIN_SEARCH_LENGTH = 2
        const val MAX_SEARCH_LIMIT = 50
    }
}
