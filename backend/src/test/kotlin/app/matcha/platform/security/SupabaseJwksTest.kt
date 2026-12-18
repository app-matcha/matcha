package app.matcha.platform.security

import app.matcha.support.TestTokens
import app.matcha.support.TestTokens.Claims
import com.nimbusds.jose.jwk.JWKSet
import com.sun.net.httpserver.HttpServer
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.security.oauth2.jwt.JwtException
import java.net.InetSocketAddress
import java.util.UUID

class SupabaseJwksTest {
    private val server =
        HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0).apply {
            createContext("/auth/v1/.well-known/jwks.json") { exchange ->
                val body = JWKSet(TestTokens.key.toPublicJWK()).toString().toByteArray()
                exchange.responseHeaders.add("Content-Type", "application/json")
                exchange.sendResponseHeaders(200, body.size.toLong())
                exchange.responseBody.use { it.write(body) }
            }
            start()
        }
    private val url = "http://127.0.0.1:${server.address.port}"
    private val decoder = SecurityConfig().jwtDecoder(SupabaseProperties(url))

    @AfterEach
    fun stop() {
        server.stop(0)
    }

    @Test
    fun `the production decoder accepts a token signed by a key in the project's JWKS`() {
        val id = UUID.randomUUID()
        val jwt = decoder.decode(TestTokens.sign(Claims(id, isAnonymous = true, issuer = "$url/auth/v1")))
        assertThat(jwt.subject).isEqualTo(id.toString())
        assertThat(jwt.getClaimAsBoolean("is_anonymous")).isTrue()
    }

    @Test
    fun `the production decoder refuses a token from another issuer`() {
        assertThatThrownBy { decoder.decode(TestTokens.sign(Claims(UUID.randomUUID(), isAnonymous = false))) }
            .isInstanceOf(JwtException::class.java)
    }
}
