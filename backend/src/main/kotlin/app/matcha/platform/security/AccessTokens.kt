package app.matcha.platform.security

import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtException
import org.springframework.stereotype.Component

@Component
class AccessTokens(
    private val decoder: JwtDecoder,
) {
    fun verify(token: String): CurrentUser? =
        try {
            CurrentUserResolver.fromJwt(decoder.decode(token))
        } catch (ignored: JwtException) {
            // NOTE: a token that does not verify names no user.
            null
        }
}
