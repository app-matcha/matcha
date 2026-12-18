package app.matcha.interactions.application

import app.matcha.interactions.DeckExclusions
import app.matcha.interactions.domain.SwipeRepository
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.time.Duration
import java.util.UUID

/** Which places a deck leaves out because the person swiped them recently, and which it may show again. */
@Service
@Transactional(readOnly = true)
class DeckExclusionQueries(
    private val swipes: SwipeRepository,
    private val clock: Clock,
) : DeckExclusions {
    override fun hiddenFromDeck(userId: UUID): Set<UUID> = swipes.hiddenFromDeck(userId, clock.instant() - SWIPE_MEMORY)

    override fun secondLooks(userId: UUID): Set<UUID> {
        val now = clock.instant()
        return swipes.skippedOnly(userId = userId, swipedSince = now - SWIPE_MEMORY, skippedBefore = now - SECOND_LOOK_AFTER)
    }

    private companion object {
        val SWIPE_MEMORY: Duration = Duration.ofDays(14)
        val SECOND_LOOK_AFTER: Duration = Duration.ofDays(1)
    }
}
