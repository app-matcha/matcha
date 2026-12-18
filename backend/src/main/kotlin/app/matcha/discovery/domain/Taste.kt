package app.matcha.discovery.domain

import app.matcha.catalog.MatchReason
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantTraits
import app.matcha.interactions.Signal
import kotlin.math.roundToInt
import kotlin.math.tanh

class Taste private constructor(
    private val weights: Map<String, Double>,
    private val liked: Map<String, Int>,
    private val price: Int?,
) {
    val isKnown get() = weights.isNotEmpty()

    fun fit(traits: RestaurantTraits?): Int {
        val tags = traits?.tags.orEmpty().sumOf { weights[it] ?: 0.0 }
        val score = tags + if (price != null && traits?.priceLevel == price) PRICE_WEIGHT else 0.0
        return (HALF + HALF * tanh(score / SCALE)).roundToInt().coerceIn(minimumValue = 0, maximumValue = MAX_FIT)
    }

    fun reasons(
        card: RestaurantCard,
        traits: RestaurantTraits?,
    ): List<MatchReason> =
        listOfNotNull(
            traits
                ?.tags
                ?.filter { liked.getOrDefault(it, 0) > 0 }
                ?.maxByOrNull { liked.getValue(it) }
                ?.let { MatchReason("liked", mapOf("count" to liked.getValue(it), "tag" to it)) },
            traits?.priceLevel?.takeIf { it == price }?.let { MatchReason("price", mapOf("level" to it)) },
            card.distanceM?.takeIf { it <= NEARBY_M }?.let { MatchReason("distance", mapOf("meters" to it)) },
            card.closesAt?.takeIf { card.isOpenNow == true }?.let { MatchReason("open_until", mapOf("time" to it)) },
        )

    companion object {
        private const val MAX_FIT = 100
        private const val HALF = MAX_FIT / 2.0
        private const val SCALE = 4.0
        private const val PRICE_WEIGHT = 0.5
        private const val CRAVING_WEIGHT = 1.5
        private const val NEARBY_M = 1000

        private val SIGNAL_WEIGHTS =
            mapOf(Signal.LIKE to 1.0, Signal.SAVE to 1.5, Signal.SKIP to -0.25, Signal.REJECT to -1.5)

        private val CRAVING_TAGS =
            mapOf(
                "cosy" to listOf("japanese", "portuguese"),
                "pizza" to listOf("pizza", "italian"),
                "seafood" to listOf("seafood", "portuguese"),
                "light" to listOf("healthy-food", "mediterranean"),
                "brunch" to listOf("brunch", "bakery", "coffee"),
            )

        fun fromSignals(
            signals: List<Pair<RestaurantTraits, Signal>>,
            cravings: List<String>,
        ): Taste {
            val weights = mutableMapOf<String, Double>()
            cravings.flatMap { CRAVING_TAGS[it] ?: listOf(it) }.forEach { weights.merge(it, CRAVING_WEIGHT, Double::plus) }
            signals.forEach { (traits, signal) ->
                traits.tags.forEach { weights.merge(it, SIGNAL_WEIGHTS.getValue(signal), Double::plus) }
            }
            val positive = signals.filter { it.second == Signal.LIKE || it.second == Signal.SAVE }.map { it.first }
            val liked = positive.flatMap { it.tags }.groupingBy { it }.eachCount()
            val price =
                positive
                    .mapNotNull { it.priceLevel }
                    .groupingBy { it }
                    .eachCount()
                    .maxByOrNull { it.value }
                    ?.key
            return Taste(weights, liked, price)
        }
    }
}
