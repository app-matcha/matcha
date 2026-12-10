package app.matcha.platform.security

import java.util.UUID

/**
 * The caller, taken from a verified Supabase access token. Guests have an
 * anonymous session: a stable [id] from first launch and no email.
 */
data class CurrentUser(
    val id: UUID,
    val isGuest: Boolean,
) {
    /** Refuses the action for guests with 403 `account_required` (constitution principle VI). */
    fun requireAccount() {
        if (isGuest) throw AccountRequiredException()
    }
}

class AccountRequiredException : RuntimeException("This action needs an account")
