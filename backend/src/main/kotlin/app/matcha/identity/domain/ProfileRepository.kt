package app.matcha.identity.domain

import java.util.UUID

interface ProfileRepository {
    fun createIfMissing(
        userId: UUID,
        isGuest: Boolean,
    )

    fun lock(userId: UUID): Profile

    fun save(profile: Profile)

    fun usernameTaken(
        username: String,
        exceptUserId: UUID,
    ): Boolean

    fun preferences(userId: UUID): Preferences

    fun savePreferences(
        userId: UUID,
        preferences: Preferences,
    )

    fun delete(userId: UUID): Boolean
}

class UsernameTakenException : RuntimeException("Username is taken")
