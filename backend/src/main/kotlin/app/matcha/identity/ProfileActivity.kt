package app.matcha.identity

import java.util.UUID

/** Implemented by the module that records swipes and saves, so identity can show them without depending on it. */
interface ProfileActivity {
    /** The activity of [userId]. */
    fun counts(userId: UUID): ActivityCounts
}
