package app.matcha.discovery

import app.matcha.catalog.domain.OpeningInterval
import app.matcha.contracts.OpenApiContractIT
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockHttpServletRequestDsl
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.time.LocalDate
import java.time.ZoneId
import java.util.UUID

@IntegrationTest
class DeckReachIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val json: JsonMapper,
) {
    private val userId = UUID.randomUUID()
    private val token = "Bearer ${TestTokens.guest(userId)}"
    private val allDay = (1..7).map { OpeningInterval(weekday = it, opensMinute = 0, closesMinute = OpeningInterval.MINUTES_PER_DAY) }

    // NOTE: a place can only be published inside a Lisbon area, so each test has its own spot in the city,
    // more than 2 km from the places of every other test.

    private fun deck(
        at: Pair<Double, Double>,
        distanceKm: String? = null,
    ) = deck {
        param("lat", at.first.toString())
        param("lng", at.second.toString())
        distanceKm?.let { param("distance_km", it) }
    }

    private fun deck(place: MockHttpServletRequestDsl.() -> Unit): List<Pair<UUID, String>> {
        val body =
            mvc
                .get("/v1/deck") {
                    header("Authorization", token)
                    param("limit", "50")
                    place()
                }.andExpect { status { isOk() } }
                .andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }
                .andReturn()
                .response.contentAsString
        val cards: JsonNode = json.readTree(body)["cards"]
        return (0 until cards.size()).map { UUID.fromString(cards[it]["id"].asString()) to cards[it]["tier"].asString() }
    }

    private fun swipe(
        restaurantId: UUID,
        action: String,
    ) = mvc
        .post("/v1/swipes") {
            header("Authorization", token)
            contentType = MediaType.APPLICATION_JSON
            content =
                """{"swipes":[{"id":"${UUID.randomUUID()}","restaurant_id":"$restaurantId","action":"$action",""" +
                """"client_ts":"2026-12-11T12:00:00Z"}]}"""
        }.andExpect { status { isOk() } }

    private fun swipedDaysAgo(
        restaurantId: UUID,
        days: Int,
    ) = jdbc.update(
        "update interactions_swipe set created_at = now() - make_interval(days => ?) where user_id = ? and restaurant_id = ?",
        days,
        userId,
        restaurantId,
    )

    @Test
    fun `with no distance asked for, the deck reaches further out after the places nearby`() {
        val at = 38.7440 to -9.1850
        val near = restaurants.published("Reach Near", at, hours = allDay)
        val far = restaurants.published("Reach Far", at.first + 0.027 to at.second, hours = allDay)

        val cards = deck(at)

        assertThat(cards).contains(near to "nearby", far to "further")
        assertThat(cards.indexOf(near to "nearby")).isLessThan(cards.indexOf(far to "further"))
        assertThat(cards.filter { it.second == "nearby" }).containsExactly(near to "nearby")
    }

    @Test
    fun `a deck for an area carries on with the places nearest to it`() {
        val inside = restaurants.published("Reach Oceanário", 38.7633 to -9.0937, hours = allDay)
        val nextDoor = restaurants.published("Reach Olivais", 38.7720 to -9.1180, hours = allDay)

        val cards = deck { param("area_id", "parque-das-nacoes") }

        assertThat(cards).contains(inside to "nearby", nextDoor to "further")
        assertThat(cards.takeWhile { it.second == "nearby" }).contains(inside to "nearby")
        assertThat(cards.first { it.second == "further" }).isEqualTo(nextDoor to "further")
        assertThat(cards.dropWhile { it.second == "nearby" }).allMatch { it.second == "further" }
    }

    @Test
    fun `within reach, an open place comes before a closed one and a closer place before a further one`() {
        val at = 38.7700 to -9.1600
        val tomorrow =
            LocalDate
                .now(ZoneId.of("Europe/Lisbon"))
                .plusDays(1)
                .dayOfWeek.value
        val closed =
            restaurants.published(
                "Order Closed",
                at,
                hours = listOf(OpeningInterval(weekday = tomorrow, opensMinute = 180, closesMinute = 181)),
            )
        val openFurther = restaurants.published("Order Open Further", at.first + 0.0045 to at.second, hours = allDay)
        val open = restaurants.published("Order Open", at, hours = allDay)

        assertThat(deck(at, distanceKm = "1").map { it.first }).containsExactly(open, openFurther, closed)
    }

    @Test
    fun `when nothing new is left, places skipped more than a day ago come back, and liked or rejected ones do not`() {
        val at = 38.7520 to -9.1450
        val fresh = restaurants.published("Look Fresh", at)
        val skippedToday = restaurants.published("Look Skipped Today", at)
        val skipped = restaurants.published("Look Skipped", at)
        val liked = restaurants.published("Look Liked", at)
        val rejected = restaurants.published("Look Rejected", at)
        swipe(skippedToday, "skip")
        swipe(skipped, "skip")
        swipe(liked, "like")
        swipe(rejected, "skip")
        listOf(skipped, liked, rejected).forEach { swipedDaysAgo(it, 2) }
        mvc
            .post("/v1/recommendations/$rejected/reject") { header("Authorization", token) }
            .andExpect { status { isNoContent() } }

        assertThat(deck(at, distanceKm = "0.01")).containsExactly(fresh to "nearby", skipped to "second_look")

        swipe(skipped, "skip")
        assertThat(deck(at, distanceKm = "0.01")).containsExactly(fresh to "nearby")
    }
}
