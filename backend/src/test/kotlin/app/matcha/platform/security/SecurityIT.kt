package app.matcha.platform.security

import app.matcha.support.IntegrationTest
import app.matcha.support.TestTokens
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController
import java.time.Instant
import java.util.UUID

@RestController
class SecurityProbeController {
    @GetMapping("/__test/whoami")
    fun whoami(user: CurrentUser) = user

    @GetMapping("/__test/account-only")
    fun accountOnly(user: CurrentUser): Map<String, String> {
        user.requireAccount()
        return mapOf("ok" to "yes")
    }
}

@IntegrationTest
class SecurityIT(
    @Autowired val mvc: MockMvc,
) {
    @Test
    fun `health is open`() {
        mvc.get("/health").andExpect { status { isOk() } }
    }

    @Test
    fun `a request without a token gets a 401 problem`() {
        mvc.get("/__test/whoami").andExpect {
            status { isUnauthorized() }
            header { string("WWW-Authenticate", "Bearer") }
            content { contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON) }
            jsonPath("$.code") { value("unauthorized") }
            jsonPath("$.status") { value(401) }
        }
    }

    @Test
    fun `a guest session is a user with isGuest set`() {
        val id = UUID.randomUUID()
        mvc
            .get("/__test/whoami") { header("Authorization", "Bearer ${TestTokens.guest(id)}") }
            .andExpect {
                status { isOk() }
                jsonPath("$.id") { value(id.toString()) }
                jsonPath("$.is_guest") { value(true) }
            }
    }

    @Test
    fun `guests get 403 account_required on gated actions`() {
        mvc
            .get("/__test/account-only") { header("Authorization", "Bearer ${TestTokens.guest()}") }
            .andExpect {
                status { isForbidden() }
                jsonPath("$.code") { value("account_required") }
            }
        mvc
            .get("/__test/account-only") { header("Authorization", "Bearer ${TestTokens.account()}") }
            .andExpect { status { isOk() } }
    }

    @Test
    fun `tokens with the wrong issuer, audience or expiry are refused`() {
        val id = UUID.randomUUID()
        listOf(
            TestTokens.sign(id, anonymous = false, issuer = "https://other.supabase.co/auth/v1"),
            TestTokens.sign(id, anonymous = false, audience = "anon"),
            TestTokens.sign(id, anonymous = false, expiresAt = Instant.now().minusSeconds(600)),
            "not-a-jwt",
        ).forEach { token ->
            mvc
                .get("/__test/whoami") { header("Authorization", "Bearer $token") }
                .andExpect {
                    status { isUnauthorized() }
                    header { string("WWW-Authenticate", org.hamcrest.Matchers.startsWith("Bearer error=\"invalid_token\"")) }
                }
        }
    }
}
