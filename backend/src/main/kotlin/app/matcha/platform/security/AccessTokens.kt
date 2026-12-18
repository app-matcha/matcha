package app.matcha.platform.security

import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtException
import org.springframework.stereotype.Component

/** Verifies Supabase access tokens outside a request, such as when a guest hands over their old token. */
@Component
class AccessTokens(
    private val decoder: JwtDecoder,
) {
    /** The user [token] names, or null when it does not verify. */
    fun verify(token: String): CurrentUser? =
        try {
            CurrentUserResolver.fromJwt(decoder.decode(token))
        } catch (ignored: JwtException) {
            // NOTE: a token that does not verify names no user.
            null
        }
}
