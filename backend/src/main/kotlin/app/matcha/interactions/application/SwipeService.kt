package app.matcha.interactions.application

import app.matcha.catalog.RestaurantCards
import app.matcha.interactions.RecordedSwipes
import app.matcha.interactions.SwipeInput
import app.matcha.interactions.SwipeRecorded
import app.matcha.interactions.SwipeRecorder
import app.matcha.interactions.SwipeUndone
import app.matcha.interactions.domain.Swipe
import app.matcha.interactions.domain.SwipeAction
import app.matcha.interactions.domain.SwipeRepository
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.util.UUID

/** Records swipes and takes them back; a swipe that saves a place saves it, and undoing it unsaves it. */
@Service
@Transactional
class SwipeService(
    private val swipes: SwipeRepository,
    private val saved: SavedPlacesService,
    private val restaurants: RestaurantCards,
    private val events: ApplicationEventPublisher,
    private val clock: Clock,
) : SwipeRecorder {
    override fun record(
        userId: UUID,
        inputs: List<SwipeInput>,
    ): RecordedSwipes {
        requireValidRequest(inputs.size <= MAX_BATCH) { "Send at most $MAX_BATCH swipes at once" }
        val accepted = inputs.map { swipe(userId, it) }.filter { restaurants.exists(it.restaurantId) }
        val newLikes = mutableListOf<RecordedSwipes.NewLike>()
        for (swipe in accepted.filter(swipes::insert)) {
            events.publishEvent(
                SwipeRecorded(
                    userId = userId,
                    swipeId = swipe.id,
                    restaurantId = swipe.restaurantId,
                    action = swipe.action.value,
                    deckId = swipe.deckId,
                    position = swipe.position,
                    dwellMs = swipe.dwellMs,
                ),
            )
            when (swipe.action) {
                SwipeAction.SAVE -> saved.saveIfNew(userId, swipe.restaurantId)
                SwipeAction.LIKE -> newLikes += RecordedSwipes.NewLike(restaurantId = swipe.restaurantId, deckId = swipe.deckId)
                SwipeAction.SKIP -> Unit
            }
        }
        return RecordedSwipes(accepted = accepted.size, newLikes = newLikes)
    }

    fun undo(
        userId: UUID,
        swipeId: UUID,
    ) {
        val swipe = swipes.lockSwipe(id = swipeId, userId = userId) ?: throw NotFoundException("No such swipe")
        if (swipe.undoneAt != null) return
        swipes.markUndone(swipe.id, clock.instant())
        events.publishEvent(
            SwipeUndone(userId = userId, swipeId = swipe.id, restaurantId = swipe.restaurantId, action = swipe.action.value),
        )
        if (swipe.action == SwipeAction.SAVE) saved.unsave(userId, swipe.restaurantId)
    }

    private fun swipe(
        userId: UUID,
        input: SwipeInput,
    ): Swipe =
        Swipe(
            id = input.id,
            userId = userId,
            restaurantId = input.restaurantId,
            action = SwipeAction.fromValue(input.action) ?: throw InvalidRequestException("action must be like, skip or save"),
            deckId = input.deckId,
            position = input.position,
            dwellMs = input.dwellMs,
            clientTs = input.clientTs,
        )

    private companion object {
        const val MAX_BATCH = 50
    }
}
