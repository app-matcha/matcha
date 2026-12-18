package app.matcha.support

import app.matcha.platform.security.SecurityConfig
import app.matcha.platform.security.SupabaseProperties
import com.nimbusds.jose.JWSAlgorithm
import com.nimbusds.jose.JWSHeader
import com.nimbusds.jose.crypto.RSASSASigner
import com.nimbusds.jose.jwk.RSAKey
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator
import com.nimbusds.jwt.JWTClaimsSet
import com.nimbusds.jwt.SignedJWT
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Primary
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder
import java.time.Instant
import java.util.Date
import java.util.UUID

object TestTokens {
    val key: RSAKey = RSAKeyGenerator(2048).keyID("test").generate()
    const val SUPABASE_URL = "http://supabase.test"
    const val ADMIN_EMAIL = "admin@matcha.test"

    fun guest(id: UUID = UUID.randomUUID()) = sign(Claims(id, isAnonymous = true))

    fun account(id: UUID = UUID.randomUUID()) = sign(Claims(id, isAnonymous = false))

    fun admin(
        id: UUID = UUID.randomUUID(),
        email: String = ADMIN_EMAIL,
    ) = sign(Claims(id, isAnonymous = false, email = email))

    /** Signs a token carrying [claims] with the test key. */
    fun sign(claims: Claims): String {
        val set =
            JWTClaimsSet
                .Builder()
                .subject(claims.id.toString())
                .issuer(claims.issuer)
                .audience(claims.audience)
                .issueTime(Date())
                .expirationTime(Date.from(claims.expiresAt))
                .claim("role", "authenticated")
                .claim("is_anonymous", claims.isAnonymous)
                .claim("app_metadata", mapOf("provider" to claims.providers.first(), "providers" to claims.providers))
                .claim("email", claims.email)
                .build()
        return SignedJWT(JWSHeader.Builder(JWSAlgorithm.RS256).keyID(key.keyID).build(), set)
            .apply { sign(RSASSASigner(key)) }
            .serialize()
    }

    /** What a Supabase access token says about its user; the defaults make a valid token. */
    data class Claims(
        val id: UUID,
        val isAnonymous: Boolean,
        val audience: String = "authenticated",
        val issuer: String = "$SUPABASE_URL/auth/v1",
        val expiresAt: Instant = Instant.now().plusSeconds(3600),
        val providers: List<String> = listOf(if (isAnonymous) "anonymous" else "email"),
        val email: String? = null,
    )

    @TestConfiguration(proxyBeanMethods = false)
    class Decoder {
        @Bean
        @Primary
        fun testJwtDecoder(): JwtDecoder =
            NimbusJwtDecoder
                .withPublicKey(key.toRSAPublicKey())
                .signatureAlgorithm(SignatureAlgorithm.RS256)
                .build()
                .apply { setJwtValidator(SecurityConfig.supabaseTokenValidator(SupabaseProperties(SUPABASE_URL))) }
    }
}
