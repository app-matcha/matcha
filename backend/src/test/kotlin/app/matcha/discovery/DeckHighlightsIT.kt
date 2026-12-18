package app.matcha.discovery

import app.matcha.catalog.api.HighlightsCsv
import app.matcha.catalog.application.HighlightImport
import app.matcha.catalog.application.HighlightRow
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.contracts.OpenApiContractIT
import app.matcha.discovery.application.TasteService
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import app.matcha.support.single
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.nio.file.Files
import java.nio.file.Path
import java.time.Duration
import java.util.UUID

@IntegrationTest
class DeckHighlightsIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val highlights: HighlightImport,
    @Autowired val tastes: TasteService,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val json: JsonMapper,
) {
    private val allDay = (1..7).map { OpeningInterval(weekday = it, opensMinute = 0, closesMinute = OpeningInterval.MINUTES_PER_DAY) }

    // NOTE: the marks are one set for the whole catalog, so each test clears them for the tests after it.
    @AfterEach
    fun clear() {
        jdbc.update("delete from catalog_highlight")
    }

    private fun deck(
        userId: UUID,
        at: Pair<Double, Double>,
    ): JsonNode {
        val body =
            mvc
                .get("/v1/deck") {
                    header("Authorization", "Bearer ${TestTokens.guest(userId)}")
                    param("lat", at.first.toString())
                    param("lng", at.second.toString())
                    param("limit", "50")
                }.andExpect { status { isOk() } }
                .andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }
                .andReturn()
                .response.contentAsString
        return json.readTree(body)
    }

    private fun JsonNode.items() = (0 until size()).map { get(it) }

    private fun JsonNode.ids() = this["cards"].items().map { UUID.fromString(it["id"].asString()) }

    @Test
    fun `a new user sees hot and new places first, even further out, and the card does not say so`() {
        val at = 38.7300 to -9.1600
        val near = restaurants.published("Highlight Near", at, hours = allDay)
        val hotFurther = restaurants.published("Highlight Hot Further", at.first - 0.027 to at.second, hours = allDay)
        val new = restaurants.published("Highlight New", at.first + 0.0045 to at.second, hours = allDay)
        val slug = jdbc.single<String>("select slug from catalog_restaurant where id = ?", new)

        val report =
            highlights.run(
                listOf(HighlightRow(restaurant = hotFurther.toString(), kind = "hot"), HighlightRow(restaurant = slug, kind = "NEW")),
            )
        assertThat(report.hot).isEqualTo(1)
        assertThat(report.new).isEqualTo(1)

        val deck = deck(UUID.randomUUID(), at)
        assertThat(deck["algorithm_version"].asString()).isEqualTo("nearest-2")
        val ids = deck.ids()
        assertThat(ids.take(2)).containsExactly(new, hotFurther)
        assertThat(ids.indexOf(near)).isGreaterThan(1)
        deck["cards"].items().forEach { card ->
            assertThat(card.has("highlight") || card.has("kind")).isFalse()
        }
    }

    @Test
    fun `once the user's taste is known, hot and new places get no lead`() {
        val at = 38.7300 to -9.1250
        val near = restaurants.published(name = "Taste Near", at = at, tags = listOf("sushi"), hours = allDay)
        val hot = restaurants.published(name = "Taste Hot", at = at.first + 0.0045 to at.second, tags = listOf("sushi"), hours = allDay)
        highlights.run(listOf(HighlightRow(restaurant = hot.toString(), kind = "hot")))
        val userId = UUID.randomUUID()
        mvc
            .post("/v1/swipes") {
                header("Authorization", "Bearer ${TestTokens.guest(userId)}")
                contentType = MediaType.APPLICATION_JSON
                content =
                    """{"swipes":[{"id":"${UUID.randomUUID()}","restaurant_id":"$near","action":"like",""" +
                    """"client_ts":"2026-12-17T12:00:00Z"}]}"""
            }.andExpect { status { isOk() } }
        val other = restaurants.published(name = "Taste Near Two", at = at, tags = listOf("sushi"), hours = allDay)

        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(tastes.taste(userId).isKnown).isTrue()
        }
        val deck = deck(userId, at)
        assertThat(deck["algorithm_version"].asString()).isEqualTo("taste-2")
        assertThat(deck.ids().indexOf(other)).isLessThan(deck.ids().indexOf(hot))
    }

    @Test
    fun `a file with an unknown place or kind changes nothing, and a good file replaces the whole set`(
        @TempDir dir: Path,
    ) {
        val at = 38.7300 to -9.1600
        val first = restaurants.published("Mark First", at, hours = allDay)
        val second = restaurants.published("Mark Second", at, hours = allDay)
        val externalId = jdbc.single<String>("select external_id from catalog_restaurant where id = ?", first)
        val good = dir.resolve("good.csv").also { Files.writeString(it, "restaurant,kind,name\n$externalId,hot,Mark First\n") }
        assertThat(highlights.run(Files.newBufferedReader(good).use(HighlightsCsv::read)).hot).isEqualTo(1)

        val bad =
            highlights.run(
                listOf(
                    HighlightRow(restaurant = second.toString(), kind = "new"),
                    HighlightRow(restaurant = "no-such-place", kind = "hot"),
                    HighlightRow(restaurant = first.toString(), kind = "trendy"),
                ),
            )
        assertThat(bad.unknownRestaurants).containsExactly("no-such-place")
        assertThat(bad.invalidKinds).containsExactly(first.toString())
        assertThat(marked()).containsExactly(first to "hot")

        highlights.run(listOf(HighlightRow(restaurant = second.toString(), kind = "new")))
        assertThat(marked()).containsExactly(second to "new")
    }

    private fun marked() =
        jdbc.query("select restaurant_id, kind from catalog_highlight") { rs, _ ->
            rs.getObject("restaurant_id", UUID::class.java) to rs.getString("kind")
        }
}
