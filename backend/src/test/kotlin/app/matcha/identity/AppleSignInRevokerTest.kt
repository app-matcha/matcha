package app.matcha.identity

import app.matcha.identity.infrastructure.AppleProperties
import app.matcha.identity.infrastructure.AppleSignInRevoker
import com.sun.net.httpserver.HttpServer
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatCode
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.web.client.RestClient
import tools.jackson.core.type.TypeReference
import tools.jackson.databind.json.JsonMapper
import java.net.InetSocketAddress
import java.net.URLDecoder
import java.security.GeneralSecurityException
import java.security.KeyPairGenerator
import java.security.Signature
import java.security.spec.ECGenParameterSpec
import java.time.Instant
import java.util.Base64
import java.util.concurrent.CopyOnWriteArrayList

class AppleSignInRevokerTest {
    private val keys = KeyPairGenerator.getInstance("EC").apply { initialize(ECGenParameterSpec("secp256r1")) }.generateKeyPair()
    private val pem =
        "-----BEGIN PRIVATE KEY-----\n" +
            Base64.getMimeEncoder(64, "\n".toByteArray()).encodeToString(keys.private.encoded) +
            "\n-----END PRIVATE KEY-----"
    private val requests = CopyOnWriteArrayList<Pair<String, Map<String, String>>>()
    private var tokenStatus = 200
    private val server =
        HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0).apply {
            createContext("/auth/") { exchange ->
                val form =
                    exchange.requestBody
                        .readAllBytes()
                        .decodeToString()
                        .split('&')
                        .associate { field ->
                            field.split('=', limit = 2).let { (name, value) -> name to URLDecoder.decode(value, Charsets.UTF_8) }
                        }
                requests += exchange.requestURI.path to form
                val (status, body) =
                    if (exchange.requestURI.path == "/auth/token") {
                        tokenStatus to """{"access_token":"access","refresh_token":"refresh-1","id_token":"id"}"""
                    } else {
                        200 to ""
                    }
                val bytes = body.toByteArray()
                exchange.responseHeaders.add("Content-Type", "application/json")
                exchange.sendResponseHeaders(status, if (bytes.isEmpty()) -1 else bytes.size.toLong())
                exchange.responseBody.use { it.write(bytes) }
            }
            start()
        }
    private val url = "http://127.0.0.1:${server.address.port}"

    private fun revoker(privateKey: String = pem) =
        AppleSignInRevoker(
            AppleProperties(teamId = "TEAM123", keyId = "KEY123", clientId = "app.matcha", privateKey = privateKey, url = url),
            RestClient.builder(),
        )

    @AfterEach
    fun stop() {
        server.stop(0)
    }

    @Test
    fun `exchanges the code and revokes the refresh token`() {
        revoker().revoke("code-1")

        assertThat(requests.map { it.first }).containsExactly("/auth/token", "/auth/revoke")
        val (_, token) = requests[0]
        assertThat(token).containsEntry("client_id", "app.matcha")
        assertThat(token).containsEntry("code", "code-1")
        assertThat(token).containsEntry("grant_type", "authorization_code")
        val (_, revoke) = requests[1]
        assertThat(revoke).containsEntry("client_id", "app.matcha")
        assertThat(revoke).containsEntry("token", "refresh-1")
        assertThat(revoke).containsEntry("token_type_hint", "refresh_token")
        assertThat(revoke["client_secret"]).isEqualTo(token["client_secret"])
    }

    @Test
    fun `signs the client secret with the Sign in with Apple key`() {
        val now = Instant.ofEpochSecond(1_800_000_000)
        val (header, claims, signature) = revoker().clientSecret(now).split('.')

        val verifier = Signature.getInstance("SHA256withECDSAinP1363Format").apply { initVerify(keys.public) }
        verifier.update("$header.$claims".toByteArray())
        assertThat(verifier.verify(Base64.getUrlDecoder().decode(signature))).isTrue()
        assertThat(json(header)).containsEntry("alg", "ES256").containsEntry("kid", "KEY123")
        assertThat(json(claims))
            .containsEntry("iss", "TEAM123")
            .containsEntry("sub", "app.matcha")
            .containsEntry("aud", "https://appleid.apple.com")
            .containsEntry("iat", 1_800_000_000)
            .containsEntry("exp", 1_800_000_300)
    }

    @Test
    fun `reads a key whose line breaks are escaped`() {
        revoker(pem.replace(oldValue = "\n", newValue = "\\n")).revoke("code-1")

        assertThat(requests.map { it.first }).containsExactly("/auth/token", "/auth/revoke")
    }

    @Test
    fun `does nothing without the Apple key`() {
        AppleSignInRevoker(AppleProperties(url = url), RestClient.builder()).revoke("code-1")

        assertThat(requests).isEmpty()
    }

    @Test
    fun `refuses a key that is only partly set`() {
        assertThatThrownBy { AppleProperties(teamId = "TEAM123", url = url) }.isInstanceOf(IllegalStateException::class.java)
    }

    @Test
    fun `refuses a private key it cannot read`() {
        assertThatThrownBy { revoker("not a key") }.isInstanceOf(GeneralSecurityException::class.java)
    }

    @Test
    fun `a code Apple rejects does not stop the deletion`() {
        tokenStatus = 400

        assertThatCode { revoker().revoke("stale") }.doesNotThrowAnyException()
        assertThat(requests.map { it.first }).containsExactly("/auth/token")
    }

    private fun json(part: String): Map<String, Any> =
        JsonMapper().readValue(Base64.getUrlDecoder().decode(part), object : TypeReference<Map<String, Any>>() {})
}
