package app.matcha.discovery

import app.matcha.catalog.domain.OpeningInterval
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.OpenApiInteractionValidator
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import com.atlassian.oai.validator.report.LevelResolver
import com.atlassian.oai.validator.report.ValidationReport
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import java.time.LocalDate
import java.time.ZoneId
import java.util.UUID

@IntegrationTest
class DeckFiltersIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val records: KafkaRecords,
) {
    private val userId = UUID.randomUUID()
    private val token = "Bearer ${TestTokens.guest(userId)}"
    private val at = 38.6918 to -9.2156

    private fun deck(filters: String = ""): List<String> {
        val body =
            mvc
                .get("/v1/deck?lat=${at.first}&lng=${at.second}&distance_km=0.01$filters") {
                    header("Authorization", token)
                }.andExpect { status { isOk() } }
                .andExpect { match(openApi().isValid(validator)) }
                .andReturn()
                .response.contentAsString
        return Regex(""""id":"([0-9a-f-]{36})"""").findAll(body).map { it.groupValues[1] }.toList()
    }

    @Test
    fun `every card satisfies every filter`() {
        val allDay = (1..7).map { OpeningInterval(weekday = it, opensMinute = 0, closesMinute = OpeningInterval.MINUTES_PER_DAY) }
        val tomorrow =
            LocalDate
                .now(ZoneId.of("Europe/Lisbon"))
                .plusDays(1)
                .dayOfWeek.value
        val lateVeggie =
            restaurants
                .published(
                    name = "Late Veggie",
                    at = at,
                    tags = listOf("pizza", "vegetarian", "vegan"),
                    price = 1,
                    hours = allDay,
                ).toString()
        val lunchVeggie = restaurants.published(name = "Lunch Veggie", at = at, tags = listOf("pizza", "vegetarian"), price = 2).toString()
        val cheapLunch = restaurants.published("Cheap Lunch", at, price = 1).toString()
        val closedNow =
            restaurants
                .published(
                    name = "Closed Now",
                    at = at,
                    price = 1,
                    hours = listOf(OpeningInterval(weekday = tomorrow, opensMinute = 180, closesMinute = 181)),
                ).toString()

        assertThat(deck()).containsExactlyInAnyOrder(lateVeggie, lunchVeggie, cheapLunch, closedNow)
        assertThat(deck("&prices=1")).containsExactlyInAnyOrder(lateVeggie, cheapLunch, closedNow)
        assertThat(deck("&dietary=vegetarian")).containsExactlyInAnyOrder(lateVeggie, lunchVeggie)
        assertThat(deck("&dietary=vegetarian&dietary=vegan")).containsExactly(lateVeggie)
        assertThat(deck("&late_night=true")).containsExactly(lateVeggie)
        assertThat(deck("&open_now=true")).contains(lateVeggie).doesNotContain(closedNow)
        assertThat(deck("&prices=1&prices=2")).hasSize(4)

        assertThat(records.awaitEvent(topic = Topic.DISCOVERY.address, key = userId.toString(), type = "deck.served"))
            .satisfies({ assertThat(Contracts.validateEvent(it)).isEmpty() })
    }

    @Test
    fun `unknown dietary needs and price levels are refused`() {
        listOf("dietary" to "keto", "prices" to "5").forEach { (name, value) ->
            mvc
                .get("/v1/deck") {
                    header("Authorization", token)
                    param("area_id", "belem")
                    param(name, value)
                }.andExpect { status { isBadRequest() } }
        }
    }

    private companion object {
        val validator: OpenApiInteractionValidator =
            OpenApiInteractionValidator
                .createForSpecificationUrl(Contracts.openApiPath.toUri().toString())
                .withLevelResolver(
                    LevelResolver
                        .create()
                        .withLevel("validation.request.parameter", ValidationReport.Level.IGNORE)
                        .build(),
                ).build()
    }
}
