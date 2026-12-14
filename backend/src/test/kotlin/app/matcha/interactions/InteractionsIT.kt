package app.matcha.interactions

import app.matcha.contracts.OpenApiContractIT
import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.interactions.application.InteractionsService
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.context.ApplicationEventPublisher
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import org.springframework.transaction.support.TransactionTemplate
import java.time.Duration
import java.util.UUID

@IntegrationTest
class InteractionsIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val interactions: InteractionsService,
    @Autowired val records: KafkaRecords,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val events: ApplicationEventPublisher,
    @Autowired val transactions: TransactionTemplate,
) {
    private val userId = UUID.randomUUID()
    private val token = "Bearer ${TestTokens.guest(userId)}"

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private fun swipe(
        restaurantId: UUID,
        action: String,
        id: UUID = UUID.randomUUID(),
    ) = """{"id":"$id","restaurant_id":"$restaurantId","action":"$action","deck_id":"${UUID.randomUUID()}",""" +
        """"position":0,"dwell_ms":1200,"client_ts":"2026-12-10T20:00:00Z"}"""

    private fun postSwipes(vararg swipes: String) =
        mvc.post("/v1/swipes") {
            header("Authorization", token)
            contentType = MediaType.APPLICATION_JSON
            content = """{"swipes":[${swipes.joinToString(",")}]}"""
        }

    private fun deckIds(): List<String> {
        val body =
            mvc
                .get("/v1/deck") {
                    header("Authorization", token)
                    param("area_id", "belem")
                    param("limit", "50")
                }.andReturn()
                .response.contentAsString
        return Regex("\"id\":\"([0-9a-f-]{36})\"").findAll(body).map { it.groupValues[1] }.toList()
    }

    private fun savedIds(): List<String> {
        val body =
            mvc
                .get("/v1/me/saved") { header("Authorization", token) }
                .andExpect { status { isOk() } }
                .matchesContract()
                .andReturn()
                .response.contentAsString
        return Regex("\"id\":\"([0-9a-f-]{36})\"").findAll(body).map { it.groupValues[1] }.toList()
    }

    private fun event(type: String): String {
        val event = records.awaitEvent(Topic.INTERACTIONS.address, userId.toString(), type)
        assertThat(Contracts.validateEvent(event)).isEmpty()
        return event
    }

    @Test
    fun `a swipe is recorded once, even when the batch is sent again`() {
        val place = restaurants.published("Swipe Once")
        val swipeId = UUID.randomUUID()
        repeat(2) {
            postSwipes(swipe(place, "like", swipeId))
                .andExpect {
                    status { isOk() }
                    jsonPath("$.accepted") { value(1) }
                    jsonPath("$.matches") { isEmpty() }
                }.matchesContract()
        }
        assertThat(jdbc.queryForObject("select count(*) from interactions_swipe where id = ?", Int::class.java, swipeId)).isEqualTo(1)
        assertThat(event("swipe.recorded"))
            .contains("\"swipe_id\":\"$swipeId\"", "\"action\":\"like\"", "\"dwell_ms\":1200")
            .doesNotContain("\"user_id\"")
    }

    @Test
    fun `swipes on unknown restaurants are not accepted and a bad action is refused`() {
        postSwipes(swipe(UUID.randomUUID(), "like"))
            .andExpect { jsonPath("$.accepted") { value(0) } }
            .matchesContract()
        postSwipes(swipe(restaurants.published("Bad Action"), "superlike"))
            .andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }
    }

    @Test
    fun `liked and skipped places stay out of the next deck, and a rewound one comes back`() {
        val liked = restaurants.published("Deck Liked")
        val skipped = restaurants.published("Deck Skipped")
        val rewound = restaurants.published("Deck Rewound")
        val rewoundSwipe = UUID.randomUUID()
        assertThat(deckIds()).contains(liked.toString(), skipped.toString(), rewound.toString())

        postSwipes(swipe(liked, "like"), swipe(skipped, "skip"), swipe(rewound, "skip", rewoundSwipe))
        mvc
            .delete("/v1/swipes/$rewoundSwipe") { header("Authorization", token) }
            .andExpect { status { isNoContent() } }
            .matchesContract()

        assertThat(deckIds()).doesNotContain(liked.toString(), skipped.toString()).contains(rewound.toString())
        assertThat(event("swipe.undone")).contains("\"swipe_id\":\"$rewoundSwipe\"", "\"action\":\"skip\"")
    }

    @Test
    fun `a save swipe puts the place in Saved and out of the deck, and rewinding it takes it out`() {
        val place = restaurants.published("Saved By Swipe")
        val swipeId = UUID.randomUUID()
        postSwipes(swipe(place, "save", swipeId))

        assertThat(savedIds()).containsExactly(place.toString())
        assertThat(deckIds()).doesNotContain(place.toString())
        assertThat(event("restaurant.saved")).contains("\"restaurant_id\":\"$place\"")

        repeat(2) {
            mvc.delete("/v1/swipes/$swipeId") { header("Authorization", token) }.andExpect { status { isNoContent() } }
        }
        assertThat(savedIds()).isEmpty()
        assertThat(deckIds()).contains(place.toString())
        assertThat(event("restaurant.unsaved")).contains("\"restaurant_id\":\"$place\"")
    }

    @Test
    fun `someone else's swipe can't be rewound`() {
        val swipeId = UUID.randomUUID()
        postSwipes(swipe(restaurants.published("Not Yours"), "like", swipeId))
        mvc
            .delete("/v1/swipes/$swipeId") { header("Authorization", "Bearer ${TestTokens.guest()}") }
            .andExpect { status { isNotFound() } }
            .matchesContract()
    }

    @Test
    fun `profile counts likes and saves and shows taste shares by cuisine`() {
        val pizza = restaurants.published("Taste Pizza", tags = listOf("pizza"))
        val pizzaToo = restaurants.published("Taste Pizza Too", tags = listOf("pizza"))
        val sushi = restaurants.published("Taste Sushi", tags = listOf("sushi"))
        val skipped = restaurants.published("Taste Skipped", tags = listOf("seafood"))
        postSwipes(swipe(pizza, "like"), swipe(sushi, "like"), swipe(skipped, "skip"))
        mvc.put("/v1/me/saved/$pizzaToo") { header("Authorization", token) }

        mvc
            .get("/v1/me") { header("Authorization", token) }
            .andExpect {
                status { isOk() }
                jsonPath("$.stats.liked") { value(2) }
                jsonPath("$.stats.saved") { value(1) }
                jsonPath("$.taste_shares[0].category") { value("Pizza") }
                jsonPath("$.taste_shares[0].percent") { value(67) }
                jsonPath("$.taste_shares[1].category") { value("Sushi") }
                jsonPath("$.taste_shares[1].percent") { value(33) }
                jsonPath("$.taste_shares.length()") { value(2) }
            }.matchesContract()
    }

    @Test
    fun `places are saved and unsaved directly, newest first`() {
        val first = restaurants.published("Saved First")
        val second = restaurants.published("Saved Second")
        listOf(first, second, second).forEach {
            mvc
                .put("/v1/me/saved/$it") { header("Authorization", token) }
                .andExpect { status { isNoContent() } }
                .matchesContract()
        }
        assertThat(savedIds()).containsExactly(second.toString(), first.toString())

        mvc
            .delete("/v1/me/saved/$second") { header("Authorization", token) }
            .andExpect { status { isNoContent() } }
            .matchesContract()
        assertThat(savedIds()).containsExactly(first.toString())

        mvc
            .put("/v1/me/saved/${UUID.randomUUID()}") { header("Authorization", token) }
            .andExpect { status { isNotFound() } }
            .matchesContract()
    }

    @Test
    fun `a guest's swipes and saves move to the account they join, and go when the account is deleted`() {
        val accountId = UUID.randomUUID()
        val place = restaurants.published("Carried Over")
        postSwipes(swipe(place, "save"))

        transactions.executeWithoutResult { events.publishEvent(UserMerged(accountId, fromUserId = userId)) }
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(interactions.hiddenFromDeck(userId)).isEmpty()
            assertThat(interactions.hiddenFromDeck(accountId)).containsExactly(place)
        }

        transactions.executeWithoutResult { events.publishEvent(UserDeleted(accountId)) }
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(interactions.hiddenFromDeck(accountId)).isEmpty()
            assertThat(jdbc.queryForObject("select count(*) from interactions_swipe where user_id = ?", Int::class.java, accountId))
                .isZero()
        }
    }
}
