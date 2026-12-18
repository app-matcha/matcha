package app.matcha.discovery.domain

/**
 * The order of cards within a deck tier: taste fit, lowered by distance and for a place that is closed now.
 * The taste fit shown on the card stays as it is.
 */
object DeckScore {
    private const val UNKNOWN_FIT = 50.0
    private const val POINTS_PER_KM = 10.0
    private const val MAX_DISTANCE_POINTS = 40.0

    // NOTE: a penalty, not a hard rule, so the dinner places still show between lunch and dinner.
    private const val CLOSED_POINTS = 25.0
    private const val METERS_PER_KM = 1000.0

    fun score(
        tasteFit: Int?,
        distanceM: Int?,
        isOpenNow: Boolean?,
    ): Double {
        val distance = ((distanceM ?: 0) / METERS_PER_KM * POINTS_PER_KM).coerceAtMost(MAX_DISTANCE_POINTS)
        val closed = if (isOpenNow == false) CLOSED_POINTS else 0.0
        return (tasteFit?.toDouble() ?: UNKNOWN_FIT) - distance - closed
    }
}
