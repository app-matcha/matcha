package app.matcha.identity.application

import app.matcha.identity.UserUpgraded
import app.matcha.identity.domain.Profile
import app.matcha.identity.domain.ProfileRepository
import app.matcha.platform.security.AccountClosedException
import app.matcha.platform.security.CurrentUser
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Component
import java.util.UUID

/** Opens the caller's profile for a change: creates it on first use and upgrades a guest who signed in. */
@Component
class ProfileAccess(
    private val profiles: ProfileRepository,
    private val events: ApplicationEventPublisher,
) {
    /** The caller's profile, locked for the rest of the transaction. Fails when the account was closed. */
    fun current(user: CurrentUser): Profile {
        ensureOpen(user.id)
        profiles.createIfMissing(user.id, user.isGuest)
        return upgradeIfNeeded(profile = profiles.lock(user.id) ?: throw AccountClosedException(), user = user)
    }

    fun ensureOpen(userId: UUID) {
        if (profiles.isClosed(userId)) throw AccountClosedException()
    }

    /** A guest profile whose owner now has an account is upgraded and announced; any other profile is returned as is. */
    fun upgradeIfNeeded(
        profile: Profile,
        user: CurrentUser,
    ): Profile {
        if (!profile.isGuest || user.isGuest) return profile
        val upgraded = profile.copy(isGuest = false)
        profiles.save(upgraded)
        events.publishEvent(UserUpgraded(user.id, method = if ("apple" in user.providers) "apple" else "email"))
        return upgraded
    }
}
