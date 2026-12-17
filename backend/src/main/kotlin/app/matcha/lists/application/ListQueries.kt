package app.matcha.lists.application

import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.interactions.SavedPlaces
import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ListRepository
import app.matcha.platform.web.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.time.Instant
import java.util.UUID

data class ListPlacePinView(
    val restaurantId: UUID,
    val location: Point?,
)

data class ListSummaryView(
    val slug: String,
    val title: String,
    val lede: String?,
    val kind: String,
    val coverPhotoUrl: String?,
    val featured: Boolean,
    val placeCount: Int,
    val places: List<ListPlacePinView>,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badge: String?,
)

data class ListItemView(
    val position: Int,
    val tag: String?,
    val blurb: String,
    val order: String?,
    val layout: String,
    val photoUrls: List<String>,
    val restaurant: RestaurantCard,
)

data class ListDetailView(
    val slug: String,
    val title: String,
    val lede: String?,
    val kind: String,
    val coverPhotoUrl: String?,
    val featured: Boolean,
    val placeCount: Int,
    val places: List<ListPlacePinView>,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badge: String?,
    val closing: String?,
    val items: List<ListItemView>,
    val keepReading: List<ListSummaryView>,
)

@Service
@Transactional(readOnly = true)
class ListQueries(
    private val lists: ListRepository,
    private val restaurants: RestaurantCards,
    private val saved: SavedPlaces,
    private val clock: Clock,
) {
    fun lists(city: String): List<ListSummaryView> {
        val shown = shown(city)
        val cards = cards(shown)
        return shown.map { it.summary(cards) }
    }

    fun list(slug: String): ListDetailView {
        val list = shownBySlug(slug)
        val others = shown(list.cityId).filter { it.id != list.id }.take(KEEP_READING)
        val cards = cards(others + list)
        val summary = list.summary(cards)
        return ListDetailView(
            slug = summary.slug,
            title = summary.title,
            lede = summary.lede,
            kind = summary.kind,
            coverPhotoUrl = summary.coverPhotoUrl,
            featured = summary.featured,
            placeCount = summary.placeCount,
            places = summary.places,
            startsAt = summary.startsAt,
            endsAt = summary.endsAt,
            badge = summary.badge,
            closing = list.closing,
            items =
                list.items.mapNotNull { item ->
                    val card = item.restaurantId?.let(cards::get) ?: return@mapNotNull null
                    ListItemView(
                        position = item.position,
                        tag = item.tag,
                        blurb = item.blurb,
                        order = item.orderLine,
                        layout = item.layout.value,
                        photoUrls = item.photos.mapNotNull { card.photo(it) },
                        restaurant = card,
                    )
                },
            keepReading = others.map { it.summary(cards) },
        )
    }

    @Transactional
    fun save(
        userId: UUID,
        slug: String,
    ) {
        val list = shownBySlug(slug)
        val live = restaurants.live(list.items.mapNotNull { it.restaurantId }).map { it.id }
        saved.saveAll(userId, live)
    }

    private fun shown(city: String): List<CuratedList> {
        val now = clock.instant()
        return lists.live(city).filter { it.isShownAt(now) }
    }

    private fun shownBySlug(slug: String): CuratedList =
        lists.bySlug(slug)?.takeIf { it.isShownAt(clock.instant()) } ?: throw NotFoundException("No such list")

    private fun cards(lists: List<CuratedList>): Map<UUID, RestaurantCard> =
        restaurants
            .live(lists.flatMap { list -> list.items.mapNotNull { it.restaurantId } }.distinct())
            .associateBy { it.id }

    private fun CuratedList.summary(cards: Map<UUID, RestaurantCard>): ListSummaryView {
        val places = items.mapNotNull { item -> item.restaurantId?.let(cards::get) }
        val coverUrl =
            this.cover?.let { ref ->
                items
                    .firstOrNull { it.restaurantRef == ref.restaurantRef }
                    ?.restaurantId
                    ?.let(cards::get)
                    ?.photo(ref.number)
            }
        return ListSummaryView(
            slug = slug,
            title = title,
            lede = lede,
            kind = kind.value,
            coverPhotoUrl = coverUrl,
            featured = featured,
            placeCount = places.size,
            places = places.map { ListPlacePinView(it.id, it.location) },
            startsAt = startsAt,
            endsAt = endsAt,
            badge = badgeSlug,
        )
    }

    /** Photo 1 is the hero photo, 2 and up the gallery in order. */
    private fun RestaurantCard.photo(number: Int): String? = if (number == 1) heroPhotoUrl else photoUrls.getOrNull(number - 2)

    private companion object {
        const val KEEP_READING = 2
    }
}
