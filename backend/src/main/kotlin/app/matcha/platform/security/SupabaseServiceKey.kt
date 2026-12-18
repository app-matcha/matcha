package app.matcha.platform.security

import org.springframework.http.HttpHeaders

/**
 * The project's service role key, which Supabase issues in two forms: a secret key (`sb_secret_...`), sent as the
 * `apikey` header only, or a legacy service_role JWT, sent as `apikey` and as a bearer token. Any other value is
 * refused when the app starts, so a pasted typo never reaches Supabase.
 */
class SupabaseServiceKey(
    raw: String,
) {
    private val key = raw.trim()
    private val isJwt = JWT.matches(key)

    init {
        require(key.isEmpty() || key.startsWith(SECRET_PREFIX) || isJwt) {
            "SUPABASE_SERVICE_ROLE_KEY must be a secret key (sb_secret_...) or a legacy service_role JWT"
        }
    }

    /** Whether a key is set. Without one, the admin calls fail instead of quietly doing nothing. */
    val isSet: Boolean get() = key.isNotEmpty()

    /** Adds the headers the Auth and Storage admin APIs need. Fails when no key is set. */
    fun authorize(headers: HttpHeaders) {
        check(isSet) { "SUPABASE_SERVICE_ROLE_KEY is not set" }
        headers.set(API_KEY, key)
        if (isJwt) headers.setBearerAuth(key)
    }

    private companion object {
        const val API_KEY = "apikey"
        const val SECRET_PREFIX = "sb_secret_"
        val JWT = Regex("""^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$""")
    }
}
