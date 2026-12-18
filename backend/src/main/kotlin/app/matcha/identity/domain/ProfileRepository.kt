package app.matcha.identity.domain

import java.util.UUID

interface ProfileRepository {
    fun createIfMissing(
        userId: UUID,
        isGuest: Boolean,
    )

    fun lock(userId: UUID): Profile?

    fun lockAll(userIds: Collection<UUID>): List<Profile>

    fun isClosed(userId: UUID): Boolean

    fun close(
        userId: UUID,
        reason: ClosedReason,
    )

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

enum class ClosedReason(
    val value: String,
) {
    DELETED("deleted"),
    MERGED("merged"),
}

class UsernameTakenException(
    cause: Throwable,
) : RuntimeException("Username is taken", cause)
