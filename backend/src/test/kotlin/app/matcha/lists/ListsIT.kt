package app.matcha.lists

import app.matcha.catalog.application.CuratedPhotos
import app.matcha.catalog.application.Curation
import app.matcha.contracts.OpenApiContractIT
import app.matcha.lists.api.ListYaml
import app.matcha.lists.application.ListImport
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.put
import java.util.UUID

@IntegrationTest
class ListsIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val curation: Curation,
    @Autowired val photos: CuratedPhotos,
    @Autowired val import: ListImport,
    @Autowired val jdbc: JdbcTemplate,
) {
    private val userId = UUID.randomUUID()
    private val token = "Bearer ${TestTokens.guest(userId)}"

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private data class Place(
        val id: UUID,
        val slug: String,
        val placeId: String,
    )

    private fun place(name: String): Place {
        val id = restaurants.published(name)
        photos.setPhotos(id, listOf("https://photos.matcha.test/$id-1.jpg", "https://photos.matcha.test/$id-2.jpg"))
        val (slug, placeId) =
            jdbc.queryForObject("select slug, external_id from catalog_restaurant where id = ?", { rs, _ ->
                rs.getString("slug") to rs.getString("external_id")
            }, id)
        return Place(id, slug, placeId)
    }

    private fun yaml(
        slug: String,
        city: String,
        vararg places: String,
        status: String = "live",
        extra: String = "",
    ) = """
        |slug: $slug
        |city: $city
        |kind: tagged
        |status: $status
        |checked: '2026-12-15'
        |title: Test list $slug
        |lede: Places to test.
        |closing: Hungry yet?
        |$extra
        |places:
        |${places.joinToString("\n")}
        """.trimMargin()

    private fun entry(
        place: Place,
        tag: String = "Date night",
        layout: String = "lead",
        photos: String = "[1]",
        order: String? = null,
    ) = """
        |- restaurant: ${place.slug}
        |  place_id: ${place.placeId}
        |  name: Some name
        |  tag: $tag
        |  layout: $layout
        |  photos: $photos
        |  blurb: Two or three sentences about the place.
        |  ${order?.let { "order: $it" }.orEmpty()}
        |  read:
        |  - timeout.pt
        """.trimMargin()

    private fun run(vararg files: String) = import.run(files.map { ListYaml.read(it) })

    private fun city() = "test-${UUID.randomUUID().toString().take(8)}"

    @Test
    fun `a complete list imports live and is served in order with its photos`() {
        val city = city()
        val first = place("List First")
        val second = place("List Second")
        val slug = "complete-$city"
        val result =
            run(
                yaml(
                    slug,
                    city,
                    entry(first, order = "Order the oysters."),
                    entry(place = second, tag = "Late", layout = "pair", photos = "[2, 3]"),
                    extra = "cover: ${first.slug}/2",
                ),
            ).single()
        assertThat(result.issues).isEmpty()
        assertThat(result.status).isEqualTo("live")

        mvc
            .get("/v1/lists") {
                header("Authorization", token)
                param("city", city)
            }.andExpect {
                status { isOk() }
                jsonPath("$[0].slug") { value(slug) }
                jsonPath("$[0].kind") { value("tagged") }
                jsonPath("$[0].place_count") { value(2) }
                jsonPath("$[0].cover_photo_url") { value("https://photos.matcha.test/${first.id}-1.jpg") }
                jsonPath("$[0].places[1].restaurant_id") { value(second.id.toString()) }
            }.matchesContract()

        mvc
            .get("/v1/lists/$slug") { header("Authorization", token) }
            .andExpect {
                status { isOk() }
                jsonPath("$.closing") { value("Hungry yet?") }
                jsonPath("$.items[0].position") { value(1) }
                jsonPath("$.items[0].tag") { value("Date night") }
                jsonPath("$.items[0].order") { value("Order the oysters.") }
                jsonPath("$.items[0].photo_urls[0]") { value("https://photos.matcha.test/${first.id}.jpg") }
                jsonPath("$.items[0].restaurant.id") { value(first.id.toString()) }
                jsonPath("$.items[1].layout") { value("pair") }
                jsonPath("$.items[1].photo_urls.length()") { value(2) }
                jsonPath("$.items[1].order") { doesNotExist() }
                jsonPath("$.keep_reading") { isEmpty() }
            }.matchesContract()
    }

    @Test
    fun `a list with a place missing from the catalog stays a draft, says why, and is not served`() {
        val city = city()
        val known = place("List Known")
        val slug = "missing-$city"
        val missing =
            """
            |- restaurant: brilhante
            |  place_id: null
            |  name: Brilhante
            |  in_dataset: false
            |  address: Rua da Moeda 1
            |  tag: Brasserie
            |  layout: inset
            |  blurb: A brasserie opened in 2022.
            """.trimMargin()
        val result = run(yaml(slug, city, entry(known), missing)).single()

        assertThat(result.status).isEqualTo("draft")
        assertThat(result.issues).containsExactly("2. Brilhante: not in the catalog", "2. Brilhante: needs 1 photo for inset")
        assertThat(jdbc.queryForObject("select count(*) from lists_item where restaurant_ref = 'brilhante'", Int::class.java))
            .isGreaterThanOrEqualTo(1)
        mvc.get("/v1/lists/$slug") { header("Authorization", token) }.andExpect { status { isNotFound() } }.matchesContract()
        mvc
            .get("/v1/lists") {
                header("Authorization", token)
                param("city", city)
            }.andExpect { jsonPath("$") { isEmpty() } }
    }

    @Test
    fun `importing a list again updates it in place`() {
        val city = city()
        val place = place("List Again")
        val slug = "again-$city"
        run(yaml(slug, city, entry(place, tag = "Old")))
        run(yaml(slug, city, entry(place, tag = "New")))

        assertThat(jdbc.queryForObject("select count(*) from lists_list where slug = ?", Int::class.java, slug)).isEqualTo(1)
        mvc
            .get("/v1/lists/$slug") { header("Authorization", token) }
            .andExpect { jsonPath("$.items[0].tag") { value("New") } }
    }

    @Test
    fun `a badge list shows until it ends, and keep reading points at the other lists`() {
        val city = city()
        val place = place("List Badge")
        run(
            yaml("ended-$city", city, entry(place), extra = "badge: top-5-asian\nends_at: '2020-01-31'"),
            yaml("running-$city", city, entry(place), extra = "badge: top-5-asian\nends_at: '2999-01-31'\nfeatured: true"),
            yaml("other-$city", city, entry(place)),
        )

        mvc
            .get("/v1/lists") {
                header("Authorization", token)
                param("city", city)
            }.andExpect {
                jsonPath("$.length()") { value(2) }
                jsonPath("$[0].slug") { value("running-$city") }
                jsonPath("$[0].featured") { value(true) }
                jsonPath("$[0].badge") { value("top-5-asian") }
                jsonPath("$[0].ends_at") { exists() }
            }.matchesContract()
        mvc.get("/v1/lists/ended-$city") { header("Authorization", token) }.andExpect { status { isNotFound() } }
        mvc
            .get("/v1/lists/running-$city") { header("Authorization", token) }
            .andExpect { jsonPath("$.keep_reading[0].slug") { value("other-$city") } }
            .matchesContract()
    }

    @Test
    fun `saving a list saves every place on it`() {
        val city = city()
        val first = place("List Save One")
        val second = place("List Save Two")
        val slug = "save-$city"
        run(yaml(slug, city, entry(first), entry(second)))

        repeat(2) {
            mvc.put("/v1/lists/$slug/saved") { header("Authorization", token) }.andExpect { status { isNoContent() } }.matchesContract()
        }
        val saved =
            jdbc.queryForList("select restaurant_id from interactions_saved where user_id = ?", UUID::class.java, userId)
        assertThat(saved).containsExactlyInAnyOrder(first.id, second.id)
        mvc.put("/v1/lists/no-such-list/saved") { header("Authorization", token) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `a list file that cannot be read is reported and not saved`() {
        val result =
            run(
                """
                slug: Bad Slug
                city: lisbon
                kind: listicle
                title: Bad
                places: []
                """.trimIndent(),
            ).single()
        assertThat(result.status).isNull()
        assertThat(result.issues).contains("slug must be lowercase words joined by hyphens", "kind must be ranked or tagged")
    }
}
