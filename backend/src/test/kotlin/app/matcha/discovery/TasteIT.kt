package app.matcha.discovery

import app.matcha.contracts.OpenApiContractIT
import app.matcha.identity.PreferencesUpdated
import app.matcha.identity.UserDeleted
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
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.transaction.support.TransactionTemplate
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.time.Duration
import java.util.UUID

@IntegrationTest
class TasteIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val records: KafkaRecords,
    @Autowired val events: ApplicationEventPublisher,
    @Autowired val transactions: TransactionTemplate,
    @Autowired val json: JsonMapper,
) {
    private val userId = UUID.randomUUID()
    private val token = "Bearer ${TestTokens.guest(userId)}"

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private fun place(
        name: String,
        at: Pair<Double, Double>,
        vararg tags: String,
    ) = restaurants.published(name, at, tags.toList())

    private fun swipe(
        restaurantId: UUID,
        action: String,
        id: UUID = UUID.randomUUID(),
    ) = mvc
        .post("/v1/swipes") {
            header("Authorization", token)
            contentType = MediaType.APPLICATION_JSON
            content =
                """{"swipes":[{"id":"$id","restaurant_id":"$restaurantId","action":"$action","client_ts":"2026-12-11T12:00:00Z"}]}"""
        }.andExpect { status { isOk() } }
        .matchesContract()

    private fun deck(at: Pair<Double, Double>): JsonNode =
        json.readTree(
            mvc
                .get("/v1/deck") {
                    header("Authorization", token)
                    param("lat", at.first.toString())
                    param("lng", at.second.toString())
                    param("distance_km", "0.01")
                }.andExpect { status { isOk() } }
                .matchesContract()
                .andReturn()
                .response.contentAsString,
        )

    private fun JsonNode.items() = (0 until size()).map { get(it) }

    private fun JsonNode.ids() = this["cards"].items().map { UUID.fromString(it["id"].asString()) }

    private fun JsonNode.card(id: UUID) = this["cards"].items().first { it["id"].asString() == id.toString() }

    private fun publish(event: Any) = transactions.executeWithoutResult { events.publishEvent(event) }

    @Test
    fun `liking pizza places ranks pizza first with a liked reason, a strong like is a match, and a rewound like stops counting`() {
        val at = 38.6930 to -9.2140
        val liked = (1..4).map { place("Pizza Liked $it", at, "pizza") }
        val sushi = place("Sushi Not Liked", at, "sushi")
        val pizza = place("Pizza To Find", at, "pizza")
        val likes = liked.associateWith { UUID.randomUUID() }
        likes.forEach { (place, id) -> swipe(place, "like", id) }

        val ranked = deck(at)
        assertThat(ranked["algorithm_version"].asString()).isEqualTo("taste-2")
        assertThat(ranked.ids()).containsExactly(pizza, sushi)
        val card = ranked.card(pizza)
        assertThat(card["taste_fit"].asInt()).isGreaterThanOrEqualTo(90)
        assertThat(card["match_reasons"][0]["kind"].asString()).isEqualTo("liked")
        assertThat(card["match_reasons"][0]["values"]["count"].asInt()).isEqualTo(4)
        assertThat(card["match_reasons"][0]["values"]["tag"].asString()).isEqualTo("pizza")
        assertThat(ranked.card(sushi)["taste_fit"].asInt()).isLessThan(card["taste_fit"].asInt())
        assertThat(records.awaitEvent(topic = Topic.DISCOVERY.address, key = userId.toString(), type = "deck.served"))
            .satisfies({ assertThat(Contracts.validateEvent(it)).isEmpty() })
            .contains(pizza.toString(), """"algorithm_version":"taste-2"""")

        mvc
            .get("/v1/restaurants/$pizza") { header("Authorization", token) }
            .andExpect {
                status { isOk() }
                jsonPath("$.taste_fit") { value(card["taste_fit"].asInt()) }
                jsonPath("$.summary_reason.kind") { value("liked") }
            }.matchesContract()

        swipe(pizza, "like")
            .andExpect {
                jsonPath("$.matches[0].restaurant_id") { value(pizza.toString()) }
                jsonPath("$.matches[0].taste_fit") { value(card["taste_fit"].asInt()) }
            }
        assertThat(records.awaitEvent(topic = Topic.DISCOVERY.address, key = userId.toString(), type = "match.made"))
            .satisfies({ assertThat(Contracts.validateEvent(it)).isEmpty() })
            .contains(pizza.toString())

        likes.values.forEach { mvc.delete("/v1/swipes/$it") { header("Authorization", token) } }
        val afterRewind =
            json.readTree(
                mvc
                    .get("/v1/restaurants/$sushi") { header("Authorization", token) }
                    .andReturn()
                    .response.contentAsString,
            )
        assertThat(afterRewind["match_reasons"].items().map { it["kind"].asString() }).doesNotContain("liked")
    }

    @Test
    fun `Not for me ranks similar places lower than a skip and leaves the deck`() {
        val at = 38.6926 to -9.2150
        val rejected = place("Mexican Rejected", at, "mexican")
        val mexican = place("Mexican Left", at, "mexican")
        val skipped = place("Peruvian Skipped", at, "peruvian")
        val peruvian = place("Peruvian Left", at, "peruvian")

        mvc
            .post("/v1/recommendations/$rejected/reject") { header("Authorization", token) }
            .andExpect { status { isNoContent() } }
            .matchesContract()
        swipe(skipped, "skip")

        assertThat(deck(at).ids()).containsExactly(peruvian, mexican)
        assertThat(records.awaitEvent(topic = Topic.INTERACTIONS.address, key = userId.toString(), type = "recommendation.rejected"))
            .satisfies({ assertThat(Contracts.validateEvent(it)).isEmpty() })
            .contains(rejected.toString())
        mvc
            .post("/v1/recommendations/${UUID.randomUUID()}/reject") { header("Authorization", token) }
            .andExpect { status { isNotFound() } }
            .matchesContract()
    }

    @Test
    fun `cravings seed the taste, no more than two of one cuisine come in a row, and a new user gets an unranked deck`() {
        val at = 38.6922 to -9.2130
        val pizzas = (1..3).map { place("Craving Pizza $it", at, "pizza") }
        val sushi = place("Craving Sushi", at, "sushi")

        val unranked = deck(at)
        assertThat(unranked["algorithm_version"].asString()).isEqualTo("nearest-2")
        assertThat(unranked["cards"].items().none { it.has("taste_fit") }).isTrue()

        publish(PreferencesUpdated(userId, cravings = listOf("pizza"), dietary = emptyList()))
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            val ranked = deck(at)
            assertThat(ranked["algorithm_version"].asString()).isEqualTo("taste-2")
            assertThat(ranked.ids()[2]).isEqualTo(sushi)
            assertThat(ranked.ids().take(2) + ranked.ids().last()).containsExactlyInAnyOrderElementsOf(pizzas)
        }

        publish(UserDeleted(userId))
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(deck(at)["algorithm_version"].asString()).isEqualTo("nearest-2")
        }
    }
}
