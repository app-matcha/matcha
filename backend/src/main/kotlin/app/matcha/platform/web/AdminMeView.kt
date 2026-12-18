package app.matcha.platform.web

/** The signed-in admin, for the admin app. */
data class AdminMeView(
    /** Their email, or null when the token has none. */
    val email: String?,
)
