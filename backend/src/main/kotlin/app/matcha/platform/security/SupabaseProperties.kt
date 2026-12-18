package app.matcha.platform.security

import org.springframework.boot.context.properties.ConfigurationProperties

/** The Supabase project the API trusts and calls. */
@ConfigurationProperties("matcha.supabase")
data class SupabaseProperties(
    /** The project URL. */
    val url: String,
    /** The secret key for the admin calls the API makes; empty where those calls are not needed. */
    val serviceRoleKey: String = "",
    /** The publishable key; public by design, the admin page signs in with it. */
    val anonKey: String = "",
) {
    /** The issuer tokens from this project carry. */
    val issuer: String get() = "${url.trimEnd('/')}/auth/v1"

    /** Where the project publishes its signing keys. */
    val jwksUri: String get() = "$issuer/.well-known/jwks.json"
}
