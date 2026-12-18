package app.matcha.interactions.application

import app.matcha.catalog.RestaurantCards
import app.matcha.identity.ActivityCounts
import app.matcha.identity.ProfileActivity
import app.matcha.interactions.Signal
import app.matcha.interactions.domain.InteractionsRepository
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID
import kotlin.math.roundToInt

@Service
@Transactional(readOnly = true)
class ProfileActivityQueries(
    private val interactions: InteractionsRepository,
    private val restaurants: RestaurantCards,
) : ProfileActivity {
    override fun counts(userId: UUID): ActivityCounts {
        val signals = interactions.signals(userId)
        val liked = signals.filter { it.signal == Signal.LIKE }.map { it.restaurantId }.toSet()
        val saved = signals.filter { it.signal == Signal.SAVE }.map { it.restaurantId }.toSet()
        val rejected = signals.filter { it.signal == Signal.REJECT }.map { it.restaurantId }.toSet()
        val categories =
            restaurants
                .live((liked + saved - rejected).toList())
                .flatMap { card -> card.cuisineLine?.split(CUISINE_SEPARATOR) ?: listOfNotNull(card.category) }
        val shares =
            categories
                .groupingBy { it }
                .eachCount()
                .entries
                .asSequence()
                .sortedWith(compareByDescending<Map.Entry<String, Int>> { it.value }.thenBy { it.key })
                .take(MAX_SHARES)
                .map { (category, count) -> category to (count * 100.0 / categories.size).roundToInt() }
                .toList()
        return ActivityCounts(liked = liked.size, saved = saved.size, tasteShares = shares)
    }

    private companion object {
        const val MAX_SHARES = 5
        const val CUISINE_SEPARATOR = " · "
    }
}
