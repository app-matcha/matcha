package app.matcha.interactions.application

import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.interactions.DeckExclusions
import app.matcha.interactions.Matches
import app.matcha.interactions.RecommendationRejected
import app.matcha.interactions.RestaurantSaved
import app.matcha.interactions.RestaurantUnsaved
import app.matcha.interactions.SavedPlaces
import app.matcha.interactions.SwipeRecorded
import app.matcha.interactions.SwipeUndone
import app.matcha.interactions.domain.InteractionsRepository
import app.matcha.interactions.domain.Swipe
import app.matcha.interactions.domain.SwipeAction
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.context.ApplicationEventPublisher
import org.springframework.modulith.events.ApplicationModuleListener
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.util.UUID

data class SwipeInput(
    val id: UUID,
    val restaurantId: UUID,
    val deckId: UUID?,
    val position: Int?,
    val action: String,
    val dwellMs: Int?,
    val clientTs: Instant,
)

data class MatchView(
    val restaurantId: UUID,
    val tasteFit: Int,
)

data class SwipeBatchView(
    val accepted: Int,
    val matches: List<MatchView>,
)

@Service
@Transactional
class InteractionsService(
    private val interactions: InteractionsRepository,
    private val restaurants: RestaurantCards,
    private val events: ApplicationEventPublisher,
    private val clock: Clock,
    private val matches: Matches,
) : DeckExclusions,
    SavedPlaces {
    fun record(
        userId: UUID,
        inputs: List<SwipeInput>,
    ): SwipeBatchView {
        requireValidRequest(inputs.size <= MAX_BATCH) { "Send at most $MAX_BATCH swipes at once" }
        val swipes =
            inputs.map { input ->
                val action =
                    SwipeAction.fromValue(input.action) ?: throw InvalidRequestException("action must be like, skip or save")
                Swipe(input.id, userId, input.restaurantId, action, input.deckId, input.position, input.dwellMs, input.clientTs)
            }
        val accepted = swipes.filter { restaurants.exists(it.restaurantId) }
        val made = mutableListOf<MatchView>()
        for (swipe in accepted) {
            val fit = if (swipe.action == SwipeAction.LIKE) matches.matchFit(userId, swipe.restaurantId) else null
            if (!interactions.insert(swipe)) continue
            events.publishEvent(
                SwipeRecorded(userId, swipe.id, swipe.restaurantId, swipe.action.value, swipe.deckId, swipe.position, swipe.dwellMs),
            )
            if (swipe.action == SwipeAction.SAVE) saveIfNew(userId, swipe.restaurantId)
            if (fit != null) {
                matches.matched(userId, swipe.restaurantId, swipe.deckId, fit)
                made += MatchView(swipe.restaurantId, fit)
            }
        }
        return SwipeBatchView(accepted.size, made)
    }

    fun undo(
        userId: UUID,
        swipeId: UUID,
    ) {
        val swipe = interactions.lockSwipe(swipeId, userId) ?: throw NotFoundException("No such swipe")
        if (swipe.undoneAt != null) return
        interactions.markUndone(swipe.id, clock.instant())
        events.publishEvent(SwipeUndone(userId, swipe.id, swipe.restaurantId, swipe.action.value))
        if (swipe.action == SwipeAction.SAVE) unsave(userId, swipe.restaurantId)
    }

    fun save(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (!restaurants.exists(restaurantId)) throw NotFoundException("No such restaurant")
        saveIfNew(userId, restaurantId)
    }

    override fun saveAll(
        userId: UUID,
        restaurantIds: Collection<UUID>,
    ) = restaurantIds.distinct().filter { restaurants.exists(it) }.forEach { saveIfNew(userId, it) }

    fun unsave(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (interactions.unsave(userId, restaurantId)) events.publishEvent(RestaurantUnsaved(userId, restaurantId))
    }

    fun reject(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (!restaurants.exists(restaurantId)) throw NotFoundException("No such restaurant")
        if (interactions.reject(userId, restaurantId)) events.publishEvent(RecommendationRejected(userId, restaurantId))
    }

    @Transactional(readOnly = true)
    fun saved(userId: UUID): List<RestaurantCard> = restaurants.live(interactions.savedIds(userId))

    @Transactional(readOnly = true)
    override fun hiddenFromDeck(userId: UUID): Set<UUID> = interactions.hiddenFromDeck(userId, clock.instant().minus(SWIPE_MEMORY))

    @Transactional(readOnly = true)
    override fun secondLooks(userId: UUID): Set<UUID> {
        val now = clock.instant()
        return interactions.skippedOnly(userId, now.minus(SWIPE_MEMORY), now.minus(SECOND_LOOK_AFTER))
    }

    @ApplicationModuleListener
    fun onUserDeleted(event: UserDeleted) = interactions.deleteUser(event.userId)

    @ApplicationModuleListener
    fun onUserMerged(event: UserMerged) = interactions.mergeUser(from = event.fromUserId, into = event.userId)

    private fun saveIfNew(
        userId: UUID,
        restaurantId: UUID,
    ) {
        if (interactions.save(userId, restaurantId)) events.publishEvent(RestaurantSaved(userId, restaurantId))
    }

    private companion object {
        const val MAX_BATCH = 50
        val SWIPE_MEMORY: Duration = Duration.ofDays(14)
        val SECOND_LOOK_AFTER: Duration = Duration.ofDays(1)
    }
}
