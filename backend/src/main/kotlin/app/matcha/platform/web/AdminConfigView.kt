package app.matcha.platform.web

/** What the admin page needs to sign in with Supabase. */
data class AdminConfigView(
    /** The project URL. */
    val supabaseUrl: String,
    /** The publishable key. */
    val supabaseAnonKey: String,
)
