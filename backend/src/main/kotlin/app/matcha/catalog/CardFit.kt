package app.matcha.catalog

/** How well a restaurant fits one person, and why. */
data class CardFit(
    /** The fit from 0 to 100. */
    val tasteFit: Int,
    /** The reasons to show with the fit. */
    val matchReasons: List<MatchReason>,
)
