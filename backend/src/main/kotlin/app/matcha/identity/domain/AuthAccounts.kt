package app.matcha.identity.domain

import java.util.UUID

/** The sign-in accounts behind profiles, kept by Supabase Auth. */
interface AuthAccounts {
    /** Deletes the sign-in account, so the person cannot sign in again. An account already gone counts as deleted. */
    fun delete(userId: UUID)
}
