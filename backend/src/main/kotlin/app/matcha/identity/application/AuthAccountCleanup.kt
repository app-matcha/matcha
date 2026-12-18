package app.matcha.identity.application

import app.matcha.identity.UserDeleted
import app.matcha.identity.domain.AuthAccounts
import org.springframework.modulith.events.ApplicationModuleListener
import org.springframework.stereotype.Component

/**
 * Deletes the sign-in account once a profile is deleted. When the call fails, or Supabase admin access is not set up,
 * the event stays incomplete and the outbox retries it.
 */
@Component
class AuthAccountCleanup(
    private val accounts: AuthAccounts,
) {
    @ApplicationModuleListener
    fun onUserDeleted(event: UserDeleted) {
        accounts.delete(event.userId)
    }
}
