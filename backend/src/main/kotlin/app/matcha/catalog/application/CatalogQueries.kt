package app.matcha.catalog.application

import app.matcha.catalog.CardQuery
import app.matcha.catalog.MatchReason
import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.domain.AreaRepository
import app.matcha.catalog.domain.DeckRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.HighlightRepository
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.domain.TagRepository
import app.matcha.catalog.pointOf
import app.matcha.platform.errors.requireValidRequest
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.util.UUID

data class AreaView(
    val id: String,
    val name: String,
    val city: String,
    val placeCount: Int,
    val distanceM: Int?,
)

data class TagView(
    val id: UUID,
    val kind: String,
    val slug: String,
    val label: String,
)

data class ExploreView(
    val hot: List<RestaurantCard>,
    val new: List<RestaurantCard>,
)

data class HoursView(
    val weekday: Int,
    val opens: String,
    val closes: String,
)

data class BookingView(
    val provider: String,
    val url: String,
)

data class DishView(
    val name: String,
    val priceCents: Int?,
    val photoUrl: String?,
)

data class RestaurantDetailView(
    val id: UUID,
    val slug: String,
    val name: String,
    val cuisineLine: String?,
    val category: String?,
    val priceLevel: Int?,
    val priceRange: String?,
    val area: String?,
    val closesAt: String?,
    val isOpenNow: Boolean?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String>,
    val location: Point?,
    val address: String?,
    val phone: String?,
    val menuUrl: String?,
    val menuPhotoUrls: List<String>,
    val dishes: List<DishView>,
    val hours: List<HoursView>,
    val booking: BookingView?,
    val tasteFit: Int?,
    val summaryReason: MatchReason?,
    val matchReasons: List<MatchReason>,
)

/** What the app browses: areas, tags, the Explore shelves and search. */
@Service
@Transactional(readOnly = true)
class CatalogQueries(
    private val areas: AreaRepository,
    private val tags: TagRepository,
    private val highlights: HighlightRepository,
    private val decks: DeckRepository,
    private val finder: RestaurantFinder,
    private val cards: RestaurantCards,
    private val clock: Clock,
) {
    fun areas(
        lat: Double?,
        lng: Double?,
    ): List<AreaView> =
        areas.areas(pointOf(lat, lng)?.let { GeoPoint(it.lat, it.lng) }).map {
            AreaView(it.id, it.name, it.city, it.placeCount, it.distanceM)
        }

    fun tags(): List<TagView> = tags.tags().map { TagView(it.id, it.kind.value, it.slug, it.label) }

    /** The live places a curator marked hot or new, nearest to [lat] and [lng] first when given. */
    fun explore(
        lat: Double?,
        lng: Double?,
    ): ExploreView {
        val near = pointOf(lat, lng)
        return ExploreView(shelf(Highlight.HOT, near), shelf(Highlight.NEW, near))
    }

    private fun shelf(
        kind: Highlight,
        near: Point?,
    ): List<RestaurantCard> {
        val ids = highlights.highlighted(kind)
        if (ids.isEmpty()) return emptyList()
        return cards.cards(cards.candidates(CardQuery(null, near, null, ids.size, emptySet(), only = ids)))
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
        val near = pointOf(lat, lng)?.let { GeoPoint(it.lat, it.lng) }
        return decks.search(text, near, limit).mapNotNull { finder.details(it.id)?.ifLive()?.card(it.distanceM, clock.instant()) }
    }

    private companion object {
        const val MIN_SEARCH_LENGTH = 2
        const val MAX_SEARCH_LIMIT = 50
    }
}
