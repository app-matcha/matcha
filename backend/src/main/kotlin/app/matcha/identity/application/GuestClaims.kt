package app.matcha.identity.application

import app.matcha.identity.UserMerged
import app.matcha.identity.domain.ClosedReason
import app.matcha.identity.domain.ProfileRepository
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.security.AccessTokens
import app.matcha.platform.security.AccountClosedException
import app.matcha.platform.security.CurrentUser
import app.matcha.platform.security.requireAccount
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

/** Moves what a guest session collected into the signed-in account and closes the guest. */
@Service
@Transactional
class GuestClaims(
    private val profiles: ProfileRepository,
    private val access: ProfileAccess,
    private val tokens: AccessTokens,
    private val events: ApplicationEventPublisher,
) {
    fun claimGuest(
        user: CurrentUser,
        guestToken: String,
    ) {
        user.requireAccount()
        val guest =
            tokens.verify(guestToken)?.takeIf { it.isGuest && it.id != user.id && !profiles.isClosed(it.id) }
                ?: throw invalidGuestToken()
        access.ensureOpen(user.id)
        profiles.createIfMissing(user.id, isGuest = false)
        val locked = profiles.lockAll(listOf(user.id, guest.id)).associateBy { it.userId }
        access.upgradeIfNeeded(profile = locked[user.id] ?: throw AccountClosedException(), user = user)
        requireValidGuest(locked[guest.id]?.isGuest == true)
        profiles.delete(guest.id)
        profiles.close(guest.id, ClosedReason.MERGED)
        events.publishEvent(UserMerged(user.id, fromUserId = guest.id))
    }

    private fun requireValidGuest(isValid: Boolean) {
        if (!isValid) throw invalidGuestToken()
    }

    private fun invalidGuestToken() =
        InvalidRequestException(message = "The guest token is invalid, expired or not a guest session", code = "invalid_guest_token")
}
