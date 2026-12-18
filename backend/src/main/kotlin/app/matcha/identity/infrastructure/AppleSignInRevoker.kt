package app.matcha.identity.infrastructure

import app.matcha.identity.domain.AppleSignIn
import org.slf4j.LoggerFactory
import org.springframework.http.MediaType
import org.springframework.stereotype.Component
import org.springframework.util.LinkedMultiValueMap
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import java.security.KeyFactory
import java.security.PrivateKey
import java.security.Signature
import java.security.spec.PKCS8EncodedKeySpec
import java.time.Instant
import java.util.Base64

/** Revokes the app's Apple tokens through Apple's REST API. */
@Component
class AppleSignInRevoker(
    private val apple: AppleProperties,
    builder: RestClient.Builder,
) : AppleSignIn {
    private val log = LoggerFactory.getLogger(javaClass)
    private val client = builder.baseUrl(apple.url.trimEnd('/')).build()

    private val isConfigured = apple.privateKey.isNotBlank()

    init {
        // A key that cannot be read fails startup instead of every account deletion.
        if (isConfigured) privateKey()
    }

    override fun revoke(authorizationCode: String) {
        if (!isConfigured) {
            // NOTE: Deletion goes ahead so a person can always leave; the error makes the missing key visible.
            log.error("APPLE_TEAM_ID, APPLE_KEY_ID, APPLE_CLIENT_ID and APPLE_PRIVATE_KEY are not set; Sign in with Apple was not revoked")
            return
        }
        try {
            val secret = clientSecret(Instant.now())
            val tokens =
                post(
                    "/auth/token",
                    "client_id" to apple.clientId,
                    "client_secret" to secret,
                    "code" to authorizationCode,
                    "grant_type" to "authorization_code",
                ).body(AppleTokens::class.java)
            val refreshToken = tokens?.refreshToken
            if (refreshToken == null) {
                log.error("Apple returned no refresh token; Sign in with Apple was not revoked")
                return
            }
            post(
                "/auth/revoke",
                "client_id" to apple.clientId,
                "client_secret" to secret,
                "token" to refreshToken,
                "token_type_hint" to "refresh_token",
            ).toBodilessEntity()
        } catch (e: RestClientException) {
            log.error("Sign in with Apple could not be revoked", e)
        }
    }

    private fun post(
        path: String,
        vararg fields: Pair<String, String>,
    ) = client
        .post()
        .uri(path)
        .contentType(MediaType.APPLICATION_FORM_URLENCODED)
        .body(LinkedMultiValueMap<String, String>().apply { fields.forEach { (name, value) -> add(name, value) } })
        .retrieve()

    /** An ES256 JWT signed with the Sign in with Apple key, as Apple's token endpoints require. */
    internal fun clientSecret(now: Instant): String {
        val header = """{"alg":"ES256","kid":"${apple.keyId}"}"""
        val claims =
            """{"iss":"${apple.teamId}","iat":${now.epochSecond},"exp":${now.plusSeconds(CLIENT_SECRET_LIFETIME_SECONDS).epochSecond},""" +
                """"aud":"https://appleid.apple.com","sub":"${apple.clientId}"}"""
        val input = "${base64Url(header.toByteArray())}.${base64Url(claims.toByteArray())}"
        // NOTE: JWS wants the raw r||s signature, not the DER encoding the plain SHA256withECDSA returns.
        val signature =
            Signature.getInstance("SHA256withECDSAinP1363Format").run {
                initSign(privateKey())
                update(input.toByteArray())
                sign()
            }
        return "$input.${base64Url(signature)}"
    }

    private fun privateKey(): PrivateKey {
        // An env var may carry the PEM's line breaks as literal \n.
        val pem = apple.privateKey.replace(oldValue = "\\n", newValue = "\n").replace(Regex("-----(BEGIN|END) [A-Z ]+-----"), "")
        return KeyFactory.getInstance("EC").generatePrivate(PKCS8EncodedKeySpec(Base64.getMimeDecoder().decode(pem)))
    }

    private fun base64Url(bytes: ByteArray) = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes)

    private companion object {
        const val CLIENT_SECRET_LIFETIME_SECONDS = 300L
    }
}
