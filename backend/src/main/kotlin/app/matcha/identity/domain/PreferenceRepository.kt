package app.matcha.identity.domain

import java.util.UUID

interface PreferenceRepository {
    /** The saved preferences, or the defaults when there are none yet. */
    fun preferences(userId: UUID): Preferences

    fun savePreferences(
        userId: UUID,
        preferences: Preferences,
    )
}
