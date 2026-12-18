package app.matcha.identity.application

import app.matcha.identity.infrastructure.AppleSignInRevoker
import app.matcha.platform.security.CurrentUser
import org.springframework.stereotype.Service

/** Not transactional, so the calls to Apple don't hold a database connection. */
@Service
class AccountDeletion(
    private val profiles: ProfileService,
    private val apple: AppleSignInRevoker,
) {
    /** [appleAuthorizationCode] is a fresh Sign in with Apple code; it is single use and expires within minutes. */
    fun delete(
        user: CurrentUser,
        appleAuthorizationCode: String?,
    ) {
        appleAuthorizationCode?.takeIf { it.isNotBlank() }?.let(apple::revoke)
        profiles.delete(user)
    }
}
