package app.matcha.catalog.application

import app.matcha.catalog.CardCandidate
import app.matcha.catalog.CardQuery
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.DeckQuery
import app.matcha.catalog.domain.DeckRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.HighlightRepository
import app.matcha.catalog.domain.RestaurantFinder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.time.ZoneId
import java.util.UUID

@Service
@Transactional(readOnly = true)
class RestaurantCardQueries(
    private val decks: DeckRepository,
    private val finder: RestaurantFinder,
    private val highlights: HighlightRepository,
    private val clock: Clock,
) : RestaurantCards {
    override fun candidates(query: CardQuery): List<CardCandidate> {
        val now = clock.instant()
        val entries =
            decks.deck(
                DeckQuery(
                    areaId = query.areaId,
                    near = query.near?.let { GeoPoint(it.lat, it.lng) },
                    radiusM = query.radiusM,
                    limit = query.limit,
                    excluded = query.excluded,
                    prices = query.prices,
                    dietary = query.dietary,
                    beyondArea = query.beyondArea,
                    only = query.only,
                    openAt = now.takeIf { query.openNow },
                    lateOn = now.takeIf { query.lateNight },
                ),
            )
        val hours = decks.hours(entries.map { it.id })
        return entries.map { entry ->
            val local = hours[entry.id]
            val isOpenNow =
                local?.hours?.takeIf { it.isKnown }?.isOpen(now.atZone(ZoneId.of(local.timezone ?: DEFAULT_ZONE)))
            CardCandidate(entry.id, entry.distanceM, entry.awayM, isOpenNow)
        }
    }

    override fun cards(candidates: List<CardCandidate>): List<RestaurantCard> = candidates.mapNotNull { liveCard(it.id, it.distanceM) }

    override fun live(ids: List<UUID>): List<RestaurantCard> = ids.mapNotNull { liveCard(it, null) }

    override fun exists(id: UUID) = finder.exists(id)

    override fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits> = finder.traits(ids)

    override fun highlighted(ids: Collection<UUID>): Set<UUID> = highlights.highlights(ids).keys

    private fun liveCard(
        id: UUID,
        distanceM: Int?,
    ): RestaurantCard? = finder.details(id)?.ifLive()?.card(distanceM, clock.instant())
}
