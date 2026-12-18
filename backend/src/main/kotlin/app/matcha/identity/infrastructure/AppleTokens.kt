package app.matcha.identity.infrastructure

import com.fasterxml.jackson.annotation.JsonProperty

/** The part of Apple's `/auth/token` response that revocation needs. */
internal data class AppleTokens(
    @param:JsonProperty("refresh_token") val refreshToken: String?,
)
