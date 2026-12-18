package app.matcha.discovery.application

data class DeckFilters(
    val prices: Set<Int> = emptySet(),
    val isOpenNow: Boolean = false,
    val isLateNight: Boolean = false,
    val dietary: Set<String> = emptySet(),
)

/** The filters as `deck.served` records them, leaving out the ones not set. */
internal fun DeckFilters.toEventFilters(): Map<String, Any> =
    buildMap {
        if (prices.isNotEmpty()) put("prices", prices.sorted())
        if (isOpenNow) put("open_now", true)
        if (isLateNight) put("late_night", true)
        if (dietary.isNotEmpty()) put("dietary", dietary.sorted())
    }
