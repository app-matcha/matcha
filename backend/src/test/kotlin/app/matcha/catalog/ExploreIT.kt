package app.matcha.catalog

import app.matcha.catalog.application.HighlightImport
import app.matcha.catalog.application.HighlightRow
import app.matcha.contracts.OpenApiContractIT
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.util.UUID

@IntegrationTest
class ExploreIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val highlights: HighlightImport,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val json: JsonMapper,
) {
    // NOTE: the marks are one set for the whole catalog, so each test clears them for the tests after it.
    @AfterEach
    fun clear() {
        jdbc.update("delete from catalog_highlight")
    }

    private fun get(
        path: String,
        vararg params: Pair<String, String>,
    ): JsonNode {
        val body =
            mvc
                .get(path) {
                    header("Authorization", "Bearer ${TestTokens.guest(UUID.randomUUID())}")
                    params.forEach { (name, value) -> param(name, value) }
                }.andExpect { status { isOk() } }
                .andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }
                .andReturn()
                .response.contentAsString
        return json.readTree(body)
    }

    private fun JsonNode.ids() = (0 until size()).map { UUID.fromString(get(it)["id"].asString()) }

    @Test
    fun `each shelf holds the places marked for it, nearest first`() {
        val at = 38.7400 to -9.1500
        val hotFar = restaurants.published("Explore Hot Far", at.first + 0.02 to at.second)
        val hotNear = restaurants.published("Explore Hot Near", at.first + 0.001 to at.second)
        val new = restaurants.published("Explore New", at)
        val plain = restaurants.published("Explore Plain", at)
        highlights.run(
            listOf(
                HighlightRow(restaurant = hotFar.toString(), kind = "hot"),
                HighlightRow(restaurant = hotNear.toString(), kind = "hot"),
                HighlightRow(restaurant = new.toString(), kind = "new"),
            ),
        )

        val shelves = get("/v1/explore", "lat" to at.first.toString(), "lng" to at.second.toString())

        assertThat(shelves["hot"].ids()).containsExactly(hotNear, hotFar)
        assertThat(shelves["new"].ids()).containsExactly(new)
        assertThat(shelves["hot"].ids() + shelves["new"].ids()).doesNotContain(plain)
        assertThat(shelves["hot"][0]["hero_photo_url"].asString()).isNotBlank()
    }

    @Test
    fun `with no marked places both shelves are empty`() {
        val shelves = get("/v1/explore")

        assertThat(shelves["hot"].size()).isZero()
        assertThat(shelves["new"].size()).isZero()
    }

    @Test
    fun `search finds places by name or cuisine, nearest first`() {
        val at = 38.7500 to -9.1400
        val far = restaurants.published("Zzramen Far", at.first + 0.03 to at.second)
        val near = restaurants.published("Zzramen Near", at)
        val bySushi = restaurants.published("Searchable Sushi Spot", at, tags = listOf("sushi"))

        val byName = get("/v1/search", "q" to "zzRAMEN", "lat" to at.first.toString(), "lng" to at.second.toString())
        assertThat(byName.ids()).containsExactly(near, far)
        assertThat(get("/v1/search", "q" to "sushi", "limit" to "50").ids()).contains(bySushi)
    }

    @Test
    fun `a search shorter than two characters is refused`() {
        mvc
            .get("/v1/search") {
                header("Authorization", "Bearer ${TestTokens.guest(UUID.randomUUID())}")
                param("q", " a ")
            }.andExpect { status { isBadRequest() } }
    }
}
