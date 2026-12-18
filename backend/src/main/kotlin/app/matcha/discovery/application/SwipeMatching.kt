package app.matcha.discovery.application

import app.matcha.catalog.RestaurantCards
import app.matcha.discovery.MatchMade
import app.matcha.interactions.SwipeInput
import app.matcha.interactions.SwipeRecorder
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

/** Records a batch of swipes and turns the new likes that fit the person's taste into matches. */
@Service
@Transactional
class SwipeMatching(
    private val swipes: SwipeRecorder,
    private val tastes: TasteService,
    private val restaurants: RestaurantCards,
    private val events: ApplicationEventPublisher,
    private val properties: DiscoveryProperties,
) {
    /** The taste is read once, before the batch is recorded, so a like is never matched against itself. */
    fun record(
        userId: UUID,
        inputs: List<SwipeInput>,
    ): SwipeBatchView {
        val taste = if (inputs.any { it.action == LIKE }) tastes.taste(userId).takeIf { it.isKnown } else null
        val recorded = swipes.record(userId, inputs)
        if (taste == null || recorded.newLikes.isEmpty()) return SwipeBatchView(recorded.accepted, emptyList())
        val traits = restaurants.traits(recorded.newLikes.map { it.restaurantId })
        val matches =
            recorded.newLikes.mapNotNull { like ->
                val fit = taste.fit(traits[like.restaurantId])
                if (fit < properties.matchThreshold) {
                    null
                } else {
                    events.publishEvent(MatchMade(userId = userId, restaurantId = like.restaurantId, tasteFit = fit, deckId = like.deckId))
                    SwipeBatchView.MatchView(like.restaurantId, fit)
                }
            }
        return SwipeBatchView(recorded.accepted, matches)
    }

    private companion object {
        const val LIKE = "like"
    }
}
