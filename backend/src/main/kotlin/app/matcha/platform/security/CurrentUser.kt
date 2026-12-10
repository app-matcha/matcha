package app.matcha.platform.security

import java.util.UUID

data class CurrentUser(
    val id: UUID,
    val isGuest: Boolean,
    val provider: String? = null,
) {
    fun requireAccount() {
        if (isGuest) throw AccountRequiredException()
    }
}

class AccountRequiredException : RuntimeException("This action needs an account")
