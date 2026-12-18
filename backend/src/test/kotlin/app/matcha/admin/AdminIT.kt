package app.matcha.admin

import app.matcha.catalog.application.CuratedPhotos
import app.matcha.contracts.OpenApiContractIT
import app.matcha.ingestion.ScrapeRows
import app.matcha.support.IntegrationTest
import app.matcha.support.RecordingPhotoStore
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import app.matcha.support.single
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.startsWith
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.mock.web.MockMultipartFile
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.multipart
import org.springframework.test.web.servlet.options
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import tools.jackson.databind.node.ObjectNode
import java.util.UUID

@IntegrationTest
class AdminIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val photos: CuratedPhotos,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val mapper: JsonMapper,
    @Autowired val photoStore: RecordingPhotoStore,
) {
    private val admin = "Bearer ${TestTokens.admin()}"

    // NOTE: hot and new marks are one set for the whole catalog, so each test clears them for the tests after it.
    @AfterEach
    fun clear() {
        jdbc.update("delete from catalog_highlight")
    }

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private fun ResultActionsDsl.json(): JsonNode = mapper.readTree(andReturn().response.contentAsString)

    private fun JsonNode.elements(): List<JsonNode> = (0 until size()).map { get(it) }

    private fun cuisine(): String = jdbc.single<String>("select slug from catalog_tag where kind = 'cuisine' order by slug limit 1")

    @Test
    fun `the sign-in settings are public`() {
        mvc
            .get("/v1/admin/config")
            .andExpect {
                status { isOk() }
                jsonPath("$.supabase_url") { value(TestTokens.SUPABASE_URL) }
                jsonPath("$.supabase_anon_key") { value("test-anon-key") }
            }.matchesContract()
    }

    @Test
    fun `only the admin app's origin may call the API from a browser`() {
        mvc
            .options("/v1/admin/restaurants") {
                header("Origin", "https://admin.matcha.test")
                header("Access-Control-Request-Method", "PUT")
                header("Access-Control-Request-Headers", "authorization,content-type")
            }.andExpect {
                status { isOk() }
                header { string(name = "Access-Control-Allow-Origin", value = "https://admin.matcha.test") }
            }
        mvc
            .options("/v1/admin/restaurants") {
                header("Origin", "https://evil.test")
                header("Access-Control-Request-Method", "GET")
            }.andExpect {
                status { isForbidden() }
                header { doesNotExist("Access-Control-Allow-Origin") }
            }
    }

    @Test
    fun `only listed emails get past 403`() {
        mvc.get("/v1/admin/restaurants").andExpect { status { isUnauthorized() } }.matchesContract()
        mvc
            .get("/v1/admin/restaurants") { header("Authorization", "Bearer ${TestTokens.account()}") }
            .andExpect { status { isForbidden() } }
            .matchesContract()
        mvc
            .get("/v1/admin/restaurants") { header("Authorization", "Bearer ${TestTokens.guest()}") }
            .andExpect { status { isForbidden() } }
        mvc
            .get("/v1/admin/lists") { header("Authorization", "Bearer ${TestTokens.admin(email = "someone@else.test")}") }
            .andExpect { status { isForbidden() } }
        mvc
            .get("/v1/admin/me") { header("Authorization", "Bearer ${TestTokens.admin(email = "Other-Admin@Matcha.test")}") }
            .andExpect {
                status { isOk() }
                jsonPath("$.email") { value("Other-Admin@Matcha.test") }
            }.matchesContract()
    }

    @Test
    fun `a curator adds a new place, fills it in and publishes it`() {
        val name = "Admin Tasca ${UUID.randomUUID().toString().take(8)}"
        val created = createDraft(name)
        val id = created["id"].asString()
        assertThat(created["area_id"].asString()).isNotBlank()
        assertThat(created["missing"].elements().map { it.asString() }).contains("hero_photo", "address", "price_level", "opening_hours")

        mvc
            .post("/v1/admin/restaurants/$id/publish") { header("Authorization", admin) }
            .andExpect {
                status { isConflict() }
                jsonPath("$.code") { value("not_publishable") }
            }.matchesContract()

        val body = fullDetails(id, name)
        mvc
            .put("/v1/admin/restaurants/$id") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = body
            }.andExpect {
                status { isOk() }
                jsonPath("$.missing.length()") { value(0) }
                jsonPath("$.photos.length()") { value(2) }
                jsonPath("$.dishes[0].price_cents") { value(1450) }
                jsonPath("$.hours.length()") { value(2) }
                jsonPath("$.highlight") { value("new") }
                jsonPath("$.booking_provider") { value("TheFork") }
            }.matchesContract()

        mvc
            .post("/v1/admin/restaurants/$id/publish") { header("Authorization", admin) }
            .andExpect {
                status { isOk() }
                jsonPath("$.status") { value("live") }
            }.matchesContract()

        mvc
            .get("/v1/admin/restaurants?q=${name.substringAfterLast(' ')}&status=live") { header("Authorization", admin) }
            .andExpect {
                status { isOk() }
                jsonPath("$.total") { value(1) }
                jsonPath("$.items[0].id") { value(id) }
                jsonPath("$.items[0].highlight") { value("new") }
            }.matchesContract()
    }

    @Test
    fun `saving without changes records nothing, and a bad field is a 400`() {
        val id = restaurants.published("Admin Unchanged ${UUID.randomUUID().toString().take(8)}")
        val place =
            mvc
                .get("/v1/admin/restaurants/$id") { header("Authorization", admin) }
                .andExpect { status { isOk() } }
                .matchesContract()
                .json() as ObjectNode
        val changes = { jdbc.queryForObject("select count(*) from catalog_restaurant_change where restaurant_id = ?", Int::class.java, id) }
        val before = changes()
        mvc
            .put("/v1/admin/restaurants/$id") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = mapper.writeValueAsString(place)
            }.andExpect { status { isOk() } }
        assertThat(changes()).isEqualTo(before)

        place.put("price_level", 9)
        mvc
            .put("/v1/admin/restaurants/$id") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = mapper.writeValueAsString(place)
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }

        place.put("price_level", 2)
        place
            .putArray("hours")
            .addObject()
            .put("weekday", 8)
            .put("opens_minute", 720)
            .put("closes_minute", 900)
        mvc
            .put("/v1/admin/restaurants/$id") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = mapper.writeValueAsString(place)
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }
    }

    @Test
    fun `a live place can be paused, published again and closed`() {
        val id = restaurants.published("Admin Lifecycle ${UUID.randomUUID().toString().take(8)}")
        mvc.post("/v1/admin/restaurants/$id/pause") { header("Authorization", admin) }.andExpect {
            status { isOk() }
            jsonPath("$.status") { value("paused") }
        }
        mvc.post("/v1/admin/restaurants/$id/pause") { header("Authorization", admin) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("invalid_transition") }
        }
        mvc.post("/v1/admin/restaurants/$id/publish") { header("Authorization", admin) }.andExpect {
            jsonPath("$.status") { value("live") }
        }
        mvc
            .post("/v1/admin/restaurants/$id/close") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = """{"reason": "closed_for_good"}"""
            }.andExpect {
                status { isOk() }
                jsonPath("$.status") { value("closed") }
            }.matchesContract()
    }

    @Test
    fun `a curator uploads a photo`() {
        val id = restaurants.published("Admin Photo ${UUID.randomUUID().toString().take(8)}")
        mvc
            .multipart("/v1/admin/photos?restaurant_id=$id") {
                header("Authorization", admin)
                file(MockMultipartFile("file", "dish.jpg", "image/jpeg", byteArrayOf(1, 2, 3)))
            }.andExpect {
                status { isCreated() }
                jsonPath("$.url") { value(startsWith("https://photos.test/curated/$id/")) }
            }
        assertThat(photoStore.uploaded.filter { it.startsWith("curated/$id/") }).hasSize(1)

        mvc
            .multipart("/v1/admin/photos") {
                header("Authorization", admin)
                file(MockMultipartFile("file", "notes.txt", "text/plain", byteArrayOf(1)))
            }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `a curator writes a list, picks its photos and puts it live`() {
        val id = restaurants.published("Admin List Place ${UUID.randomUUID().toString().take(8)}")
        photos.setPhotos(id, listOf("https://photos.matcha.test/$id-2.jpg"))
        val placeSlug = jdbc.single<String>("select slug from catalog_restaurant where id = ?", id)
        val slug = "admin-list-${UUID.randomUUID().toString().take(8)}"

        fun body(
            photos: String,
            endsAt: String = "null",
        ) = """
            {
              "city": "lisbon", "kind": "ranked", "status": "live", "title": "Admin picks",
              "lede": "Places to try.", "cover": "$placeSlug/2", "badge": "cais", "ends_at": $endsAt,
              "places": [{"restaurant": "$placeSlug", "name": "Some place", "layout": "pair", "blurb": "Go.", "photos": $photos}]
            }
            """.trimIndent()

        mvc
            .put("/v1/admin/lists/$slug") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = body("[1]")
            }.andExpect {
                status { isOk() }
                jsonPath("$.status") { value("draft") }
                jsonPath("$.issues.length()") { value(2) }
                jsonPath("$.list.places[0].photo_urls.length()") { value(2) }
                jsonPath("$.list.places[0].restaurant_status") { value("live") }
            }.matchesContract()

        mvc
            .put("/v1/admin/lists/$slug") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content = body(photos = "[2, 1]", endsAt = "\"2027-01-31\"")
            }.andExpect {
                status { isOk() }
                jsonPath("$.status") { value("live") }
                jsonPath("$.list.ends_at") { value("2027-01-31") }
                jsonPath("$.list.places[0].photos[0]") { value(2) }
            }.matchesContract()

        mvc.get("/v1/lists/$slug") { header("Authorization", "Bearer ${TestTokens.guest()}") }.andExpect { status { isOk() } }
        mvc
            .get("/v1/admin/lists") { header("Authorization", admin) }
            .andExpect { status { isOk() } }
            .matchesContract()
            .json()
            .let { rows -> assertThat(rows.elements().map { it["slug"].asString() }).contains(slug) }

        mvc.delete("/v1/admin/lists/$slug") { header("Authorization", admin) }.andExpect { status { isNoContent() } }.matchesContract()
        mvc.get("/v1/admin/lists/$slug") { header("Authorization", admin) }.andExpect { status { isNotFound() } }
    }

    private fun createDraft(name: String) =
        mvc
            .post("/v1/admin/restaurants") {
                header("Authorization", admin)
                contentType = MediaType.APPLICATION_JSON
                content =
                    """{"name": "$name", "location": {"lat": ${ScrapeRows.BELEM_TOWER.first}, "lng": ${ScrapeRows.BELEM_TOWER.second}}}"""
            }.andExpect {
                status { isCreated() }
                jsonPath("$.status") { value("draft") }
            }.matchesContract()
            .json()

    private fun fullDetails(
        id: String,
        name: String,
    ) = """
        {
          "name": "$name",
          "address": "Rua da Junqueira 1, Lisboa",
          "phone": "+351210000000",
          "website": "https://tasca.example",
          "location": {"lat": ${ScrapeRows.BELEM_TOWER.first}, "lng": ${ScrapeRows.BELEM_TOWER.second}},
          "price_level": 2,
          "price_range": "€15–20",
          "menu_url": "https://tasca.example/menu",
          "booking_url": "https://www.thefork.pt/restaurante/tasca-r1",
          "hero_photo_url": "https://photos.matcha.test/$id-hero.jpg",
          "photos": ["https://photos.matcha.test/$id-2.jpg", "https://photos.matcha.test/$id-3.jpg"],
          "menu_photos": ["https://photos.matcha.test/$id-menu.jpg"],
          "dishes": [{"name": "Bacalhau à Brás", "price_cents": 1450, "photo_url": "https://photos.matcha.test/$id-dish.jpg"}],
          "tags": ["${cuisine()}"],
          "hours": [{"weekday": 5, "opens_minute": 1140, "closes_minute": 120}, {"weekday": 6, "opens_minute": 720, "closes_minute": 900}],
          "highlight": "new"
        }
        """.trimIndent()
}
