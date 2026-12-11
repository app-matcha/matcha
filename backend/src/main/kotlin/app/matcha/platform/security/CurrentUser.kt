package app.matcha.platform.security

import java.util.UUID

data class CurrentUser(
    val id: UUID,
    val isGuest: Boolean,
    val providers: Set<String> = emptySet(),
) {
    fun requireAccount() {
        if (isGuest) throw AccountRequiredException()
    }
}

class AccountRequiredException : RuntimeException("This action needs an account")

class AccountClosedException : RuntimeException("This account was deleted or merged into another account")
