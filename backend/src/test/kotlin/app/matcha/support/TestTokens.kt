package app.matcha.support

import app.matcha.platform.security.SecurityConfig
import app.matcha.platform.security.SupabaseProperties
import com.nimbusds.jose.JWSAlgorithm
import com.nimbusds.jose.JWSHeader
import com.nimbusds.jose.crypto.RSASSASigner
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

/** Signs Supabase-shaped access tokens (RS256, one of the algorithms Supabase signing keys use) for tests. */
object TestTokens {
    private val key = RSAKeyGenerator(2048).keyID("test").generate()
    const val SUPABASE_URL = "http://supabase.test"

    fun guest(id: UUID = UUID.randomUUID()) = sign(id, anonymous = true)

    fun account(id: UUID = UUID.randomUUID()) = sign(id, anonymous = false)

    fun sign(
        id: UUID,
        anonymous: Boolean,
        audience: String = "authenticated",
        issuer: String = "$SUPABASE_URL/auth/v1",
        expiresAt: Instant = Instant.now().plusSeconds(3600),
    ): String {
        val claims =
            JWTClaimsSet
                .Builder()
                .subject(id.toString())
                .issuer(issuer)
                .audience(audience)
                .issueTime(Date())
                .expirationTime(Date.from(expiresAt))
                .claim("role", "authenticated")
                .claim("is_anonymous", anonymous)
                .build()
        return SignedJWT(JWSHeader.Builder(JWSAlgorithm.RS256).keyID(key.keyID).build(), claims)
            .apply { sign(RSASSASigner(key)) }
            .serialize()
    }

    /** Same validation as production, with the test key in place of Supabase's JWKS. */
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
