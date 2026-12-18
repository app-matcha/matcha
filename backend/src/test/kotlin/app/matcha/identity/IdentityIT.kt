package app.matcha.identity

import app.matcha.contracts.OpenApiContractIT
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import app.matcha.support.RecordingAuthAccounts
import app.matcha.support.TestTokens
import app.matcha.support.TestTokens.Claims
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.patch
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import java.time.Duration
import java.util.UUID

@IntegrationTest
class IdentityIT(
    @Autowired val mvc: MockMvc,
    @Autowired val records: KafkaRecords,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val authAccounts: RecordingAuthAccounts,
) {
    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private fun bearer(token: String) = "Bearer $token"

    private fun event(
        userId: UUID,
        type: String,
    ): String {
        val event = records.awaitEvent(topic = Topic.IDENTITY.address, key = userId.toString(), type = type)
        assertThat(Contracts.validateEvent(event)).isEmpty()
        return event
    }

    @Test
    fun `a guest gets a profile on first contact`() {
        val id = UUID.randomUUID()
        mvc
            .get("/v1/me") { header("Authorization", bearer(TestTokens.guest(id))) }
            .andExpect {
                status { isOk() }
                jsonPath("$.id") { value(id.toString()) }
                jsonPath("$.is_guest") { value(true) }
                jsonPath("$.stats.saved") { value(0) }
            }.matchesContract()
    }

    @Test
    fun `a guest completes onboarding with a name and cravings`() {
        val id = UUID.randomUUID()
        val token = TestTokens.guest(id)
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"name":"Rita"}"""
            }.andExpect {
                status { isOk() }
                jsonPath("$.name") { value("Rita") }
            }.matchesContract()
        assertThat(event(id, "user.onboarded"))
            .contains("\"is_guest\":true")
            .doesNotContain("\"user_id\"", "\"home_area_id\"")

        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"cravings":["ramen","natural wine"],"dietary":["vegetarian"],"notifications_enabled":false}"""
            }.andExpect {
                status { isOk() }
                jsonPath("$.cravings[1]") { value("natural wine") }
                jsonPath("$.notifications_enabled") { value(false) }
                jsonPath("$.use_location") { value(false) }
            }.matchesContract()
        assertThat(event(id, "preferences.updated")).contains(""""cravings":["ramen","natural wine"]""", """"dietary":["vegetarian"]""")
    }

    @Test
    fun `invalid preferences are refused with invalid_request`() {
        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(TestTokens.guest()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"price_levels":[9]}"""
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }
    }

    @Test
    fun `a guest who verifies an email keeps the same id and history`() {
        val id = UUID.randomUUID()
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(TestTokens.guest(id)))
                contentType = MediaType.APPLICATION_JSON
                content = """{"name":"Joana"}"""
            }.andExpect { status { isOk() } }

        mvc
            .get("/v1/me") { header("Authorization", bearer(TestTokens.account(id))) }
            .andExpect {
                status { isOk() }
                jsonPath("$.is_guest") { value(false) }
                jsonPath("$.name") { value("Joana") }
            }.matchesContract()
        assertThat(event(id, "user.upgraded")).contains(""""method":"email"""")
    }

    @Test
    fun `apple sign-in upgrades with method apple`() {
        val id = UUID.randomUUID()
        mvc.get("/v1/me") { header("Authorization", bearer(TestTokens.guest(id))) }.andExpect { status { isOk() } }
        mvc
            .get(
                "/v1/me",
            ) {
                header(
                    "Authorization",
                    bearer(TestTokens.sign(Claims(id, isAnonymous = false, providers = listOf("anonymous", "apple")))),
                )
            }.andExpect { status { isOk() } }
        assertThat(event(id, "user.upgraded")).contains(""""method":"apple"""")
    }

    @Test
    fun `a username already taken is refused and nothing changes`() {
        val taken = "tiago${UUID.randomUUID().toString().take(8)}"
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(TestTokens.account()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"username":"$taken"}"""
            }.andExpect { status { isOk() } }

        val id = UUID.randomUUID()
        val token = TestTokens.account(id)
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"name":"Ana","username":"${taken.uppercase()}"}"""
            }.andExpect {
                status { isConflict() }
                jsonPath("$.code") { value("username_taken") }
            }.matchesContract()
        mvc
            .get("/v1/me") { header("Authorization", bearer(token)) }
            .andExpect {
                jsonPath("$.name") { doesNotExist() }
                jsonPath("$.username") { doesNotExist() }
            }
    }

    @Test
    fun `a malformed username is refused`() {
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(TestTokens.account()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"username":"a b"}"""
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }.matchesContract()
    }

    @Test
    fun `an existing account claims a guest's history`() {
        val guestId = UUID.randomUUID()
        val guestToken = TestTokens.guest(guestId)
        mvc.get("/v1/me") { header("Authorization", bearer(guestToken)) }.andExpect { status { isOk() } }
        val accountId = UUID.randomUUID()

        mvc
            .post("/v1/me/claim-guest") {
                header("Authorization", bearer(TestTokens.account(accountId)))
                contentType = MediaType.APPLICATION_JSON
                content = """{"guest_token":"$guestToken"}"""
            }.andExpect { status { isNoContent() } }
            .matchesContract()

        assertThat(event(accountId, "user.merged")).contains(""""from_user_id":"$guestId"""")
        assertThat(jdbc.queryForObject("select count(*) from identity_profile where user_id = ?", Int::class.java, guestId)).isZero()

        mvc
            .post("/v1/me/claim-guest") {
                header("Authorization", bearer(TestTokens.account()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"guest_token":"$guestToken"}"""
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_guest_token") }
            }.matchesContract()
        mvc
            .get("/v1/me") { header("Authorization", bearer(guestToken)) }
            .andExpect {
                status { isUnauthorized() }
                jsonPath("$.code") { value("account_closed") }
            }.matchesContract()
    }

    @Test
    fun `a guest that already upgraded cannot be claimed with its old token`() {
        val guestId = UUID.randomUUID()
        val staleGuestToken = TestTokens.guest(guestId)
        mvc.get("/v1/me") { header("Authorization", bearer(staleGuestToken)) }.andExpect { status { isOk() } }
        mvc.get("/v1/me") { header("Authorization", bearer(TestTokens.account(guestId))) }.andExpect { status { isOk() } }

        mvc
            .post("/v1/me/claim-guest") {
                header("Authorization", bearer(TestTokens.account()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"guest_token":"$staleGuestToken"}"""
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_guest_token") }
            }
        assertThat(jdbc.queryForObject("select count(*) from identity_profile where user_id = ?", Int::class.java, guestId)).isOne()
    }

    @Test
    fun `putting preferences replaces them`() {
        val token = TestTokens.account()
        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"cravings":["ramen"],"price_levels":[2],"use_location":true}"""
            }.andExpect { status { isOk() } }
        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"cravings":["pastel de nata"]}"""
            }.andExpect {
                status { isOk() }
                jsonPath("$.cravings[0]") { value("pastel de nata") }
                jsonPath("$.price_levels") { isEmpty() }
                jsonPath("$.use_location") { value(false) }
            }.matchesContract()
    }

    @Test
    fun `preferences are read back so Settings can change one choice`() {
        val token = TestTokens.account()
        mvc
            .get("/v1/me/preferences") { header("Authorization", bearer(token)) }
            .andExpect {
                status { isOk() }
                jsonPath("$.notifications_enabled") { value(false) }
                jsonPath("$.use_location") { value(false) }
            }.matchesContract()
        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"cravings":["ramen"],"notifications_enabled":true,"use_location":true}"""
            }.andExpect { status { isOk() } }
        mvc
            .get("/v1/me/preferences") { header("Authorization", bearer(token)) }
            .andExpect {
                status { isOk() }
                jsonPath("$.cravings[0]") { value("ramen") }
                jsonPath("$.notifications_enabled") { value(true) }
                jsonPath("$.use_location") { value(true) }
            }.matchesContract()
    }

    @Test
    fun `claiming a guest needs an account and a valid guest token`() {
        mvc
            .post("/v1/me/claim-guest") {
                header("Authorization", bearer(TestTokens.guest()))
                contentType = MediaType.APPLICATION_JSON
                content = """{"guest_token":"${TestTokens.guest()}"}"""
            }.andExpect {
                status { isForbidden() }
                jsonPath("$.code") { value("account_required") }
            }.matchesContract()

        listOf(TestTokens.account(), "garbage").forEach { notAGuest ->
            mvc
                .post("/v1/me/claim-guest") {
                    header("Authorization", bearer(TestTokens.account()))
                    contentType = MediaType.APPLICATION_JSON
                    content = """{"guest_token":"$notAGuest"}"""
                }.andExpect {
                    status { isBadRequest() }
                    jsonPath("$.code") { value("invalid_guest_token") }
                }.matchesContract()
        }
    }

    @Test
    fun `deleting an Apple account takes the Sign in with Apple code and still deletes without Apple configured`() {
        val id = UUID.randomUUID()
        val token = TestTokens.account(id)
        mvc.get("/v1/me") { header("Authorization", bearer(token)) }.andExpect { status { isOk() } }

        mvc
            .delete("/v1/me") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"apple_authorization_code":"c0de"}"""
            }.andExpect { status { isNoContent() } }
            .matchesContract()
        event(id, "user.deleted")
        assertThat(jdbc.queryForObject("select count(*) from identity_profile where user_id = ?", Int::class.java, id)).isZero()
    }

    @Test
    fun `deleting an account erases the profile and closes it`() {
        val id = UUID.randomUUID()
        val token = TestTokens.account(id)
        mvc
            .patch("/v1/me") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"name":"Marta","home_area_id":"alfama"}"""
            }.andExpect { status { isOk() } }
        mvc
            .put("/v1/me/preferences") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = """{"cravings":["bifana"]}"""
            }.andExpect { status { isOk() } }

        mvc
            .delete("/v1/me") {
                header("Authorization", bearer(token))
                contentType = MediaType.APPLICATION_JSON
                content = "{}"
            }.andExpect { status { isNoContent() } }
            .matchesContract()
        event(id, "user.deleted")
        assertThat(jdbc.queryForObject("select count(*) from identity_preferences where user_id = ?", Int::class.java, id)).isZero()

        assertThat(jdbc.queryForObject("select count(*) from identity_profile where user_id = ?", Int::class.java, id)).isZero()
        await().atMost(Duration.ofSeconds(20)).untilAsserted {
            assertThat(authAccounts.deleted).contains(id)
            assertThat(completedPublications("AuthAccountCleanup", id)).isOne()
        }

        mvc
            .get("/v1/me") { header("Authorization", bearer(token)) }
            .andExpect {
                status { isUnauthorized() }
                header { string(name = "WWW-Authenticate", value = "Bearer error=\"invalid_token\"") }
                jsonPath("$.code") { value("account_closed") }
            }.matchesContract()
        mvc.delete("/v1/me") { header("Authorization", bearer(token)) }.andExpect { status { isNoContent() } }
    }

    private fun completedPublications(
        listener: String,
        userId: UUID,
    ) = jdbc.queryForObject(
        "select count(*) from event_publication_archive " +
            "where listener_id like ? and serialized_event like ? and completion_date is not null",
        Int::class.java,
        "%$listener%",
        "%$userId%",
    )
}
