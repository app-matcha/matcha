package app.matcha.identity

/** What a person has liked and saved, for their profile. */
data class ActivityCounts(
    /** How many places they liked. */
    val liked: Int,
    /** How many places they saved. */
    val saved: Int,
    /** Share per cuisine label (or category when a place has no cuisine) of liked and saved places, largest first. */
    val tasteShares: List<Pair<String, Int>>,
)
