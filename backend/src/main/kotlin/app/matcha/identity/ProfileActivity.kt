package app.matcha.identity

import java.util.UUID

data class ActivityCounts(
    val liked: Int,
    val saved: Int,
    /** Share per cuisine label (or category when a place has no cuisine) of liked and saved places, largest first. */
    val tasteShares: List<Pair<String, Int>>,
)

/** Implemented by the module that records swipes and saves, so identity can show them without depending on it. */
interface ProfileActivity {
    fun counts(userId: UUID): ActivityCounts
}
