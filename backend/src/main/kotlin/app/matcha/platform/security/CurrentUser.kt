package app.matcha.platform.security

import java.util.UUID

/** The signed-in caller, resolved from the bearer token by [CurrentUserResolver]. */
data class CurrentUser(
    /** The Supabase user id. */
    val id: UUID,
    /** Whether the caller signed in anonymously. */
    val isGuest: Boolean,
    /** The sign-in providers linked to the account, such as `apple` or `email`. */
    val providers: Set<String> = emptySet(),
)

/** Throws [AccountRequiredException] when the caller is a guest. */
fun CurrentUser.requireAccount() {
    if (isGuest) throw AccountRequiredException()
}
