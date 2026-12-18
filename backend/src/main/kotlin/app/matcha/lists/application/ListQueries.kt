package app.matcha.lists.application

import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.interactions.SavedPlaces
import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ListItem
import app.matcha.lists.domain.ListRepository
import app.matcha.lists.domain.PhotoRef
import app.matcha.lists.domain.isShownAt
import app.matcha.platform.errors.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.util.UUID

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
            isFeatured = summary.isFeatured,
            placeCount = summary.placeCount,
            places = summary.places,
            startsAt = summary.startsAt,
            endsAt = summary.endsAt,
            badge = summary.badge,
            closing = list.closing,
            items =
                list.items.mapNotNull { item ->
                    item.restaurantId?.let(cards::get)?.let { card -> item.view(card) }
                },
            keepReading = others.map { it.summary(cards) },
        )
    }

    private fun ListItem.view(card: RestaurantCard) =
        ListItemView(
            position = position,
            tag = tag,
            blurb = blurb,
            order = orderLine,
            layout = layout.value,
            photoUrls = photos.mapNotNull { card.photo(it) },
            restaurant = card,
        )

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
        val coverUrl = cover?.let { coverPhoto(ref = it, cards = cards) }
        return ListSummaryView(
            slug = slug,
            title = title,
            lede = lede,
            kind = kind.value,
            coverPhotoUrl = coverUrl,
            isFeatured = isFeatured,
            placeCount = places.size,
            places = places.map { ListPlacePinView(it.id, it.location) },
            startsAt = startsAt,
            endsAt = endsAt,
            badge = badgeSlug,
        )
    }

    private fun CuratedList.coverPhoto(
        ref: PhotoRef,
        cards: Map<UUID, RestaurantCard>,
    ): String? {
        val id = items.firstOrNull { it.restaurantRef == ref.restaurantRef }?.restaurantId
        return id?.let(cards::get)?.photo(ref.number)
    }

    // NOTE: Photo 1 is the hero photo, 2 and up the gallery in order.
    private fun RestaurantCard.photo(number: Int): String? = if (number == 1) heroPhotoUrl else photoUrls.getOrNull(number - 2)

    private companion object {
        const val KEEP_READING = 2
    }
}
