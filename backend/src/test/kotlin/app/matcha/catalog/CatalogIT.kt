package app.matcha.catalog

import app.matcha.catalog.application.Curation
import app.matcha.catalog.application.FreshnessCheck
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.contracts.OpenApiContractIT
import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.ImportReport
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import app.matcha.support.TestTokens
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.get
import java.io.StringReader
import java.time.Duration
import java.util.UUID

@IntegrationTest
class CatalogIT(
    @Autowired val mvc: MockMvc,
    @Autowired val import: PlaceImport,
    @Autowired val format: PlaceFormat,
    @Autowired val curation: Curation,
    @Autowired val freshness: FreshnessCheck,
    @Autowired val records: KafkaRecords,
    @Autowired val jdbc: JdbcTemplate,
) {
    private val token = "Bearer ${TestTokens.guest()}"

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    private fun run(vararg rows: Map<String, String>): ImportReport =
        import.run("google", "test", format.read(StringReader(ScrapeRows.csv(rows.toList()))))

    private fun restaurantId(externalId: String): UUID =
        jdbc.queryForObject("select id from catalog_restaurant where external_id = ?", UUID::class.java, externalId)!!

    private fun status(id: UUID) = jdbc.queryForObject("select status from catalog_restaurant where id = ?", String::class.java, id)

    private fun importDraft(
        name: String = "Forno Rossio",
        at: Pair<Double, Double> = ScrapeRows.ROSSIO,
    ): Pair<String, UUID> {
        val externalId = ScrapeRows.newId()
        run(ScrapeRows.placeFormat(externalId, name, at))
        return externalId to restaurantId(externalId)
    }

    private fun publishReady(id: UUID) {
        curation.setHeroPhoto(id, "https://photos.matcha.test/$id.jpg")
        curation.publish(id)
    }

    private fun event(
        id: UUID,
        type: String,
    ): String {
        val event = records.awaitEvent(Topic.CATALOG.address, id.toString(), type)
        assertThat(Contracts.validateEvent(event)).isEmpty()
        return event
    }

    @Test
    fun `an imported restaurant is assigned to the parish that contains it`() {
        val (_, rossio) = importDraft(at = ScrapeRows.ROSSIO)
        val (_, belem) = importDraft("Torre Café", ScrapeRows.BELEM_TOWER)
        val (_, porto) = importDraft("Francesinha Porto", ScrapeRows.PORTO)

        val areas = jdbc.queryForList("select id, area_id from catalog_restaurant where id in (?, ?, ?)", rossio, belem, porto)
        assertThat(areas.associate { it["id"] to it["area_id"] })
            .containsEntry(rossio, "santa-maria-maior")
            .containsEntry(belem, "belem")
            .containsEntry(porto, null)
    }

    @Test
    fun `an imported restaurant not yet reviewed is a draft and invisible`() {
        val (_, id) = importDraft()
        assertThat(status(id)).isEqualTo("draft")
        mvc
            .get("/v1/restaurants/$id") { header("Authorization", token) }
            .andExpect { status { isNotFound() } }
            .matchesContract()
    }

    @Test
    fun `a complete restaurant is published, announced and served`() {
        val (_, id) = importDraft()
        curation.setDishes(id, listOf(Dish("Margherita", 1150, null)))
        publishReady(id)
        assertThat(status(id)).isEqualTo("live")

        val tagIds = jdbc.queryForList("select tag_id from catalog_restaurant_tag where restaurant_id = ?", UUID::class.java, id)
        assertThat(event(id, "restaurant.published"))
            .contains("\"area_id\":\"santa-maria-maior\"")
            .contains(*tagIds.map { it.toString() }.toTypedArray())
            .doesNotContain("\"restaurant_id\"")

        mvc
            .get("/v1/restaurants/$id") { header("Authorization", token) }
            .andExpect {
                status { isOk() }
                jsonPath("$.name") { value("Forno Rossio") }
                jsonPath("$.cuisine_line") { value("Pizza") }
                jsonPath("$.area") { value("Santa Maria Maior") }
                jsonPath("$.price_level") { value(2) }
                jsonPath("$.hours[0].weekday") { value(1) }
                jsonPath("$.hours[0].opens") { value("12:00") }
                jsonPath("$.hours[0].closes") { value("15:00") }
                jsonPath("$.dishes[0].price_cents") { value(1150) }
                jsonPath("$.is_open_now") { isBoolean() }
                jsonPath("$.taste_fit") { doesNotExist() }
            }.matchesContract()
    }

    @Test
    fun `publishing is refused with the missing fields listed`() {
        val externalId = ScrapeRows.newId()
        run(ScrapeRows.listFormat(externalId, "Sem Tudo", extra = mapOf("category" to "bars")))
        val id = restaurantId(externalId)

        assertThatThrownBy { curation.publish(id) }
            .isInstanceOf(NotPublishableException::class.java)
            .satisfies({
                assertThat(
                    (it as NotPublishableException).missing,
                ).containsExactly("hero_photo", "cuisine_tags", "price_level", "opening_hours")
            })
        assertThat(status(id)).isEqualTo("draft")
    }

    @Test
    fun `photo URLs must be absolute https URLs`() {
        val (_, id) = importDraft()
        val bad = listOf("http://photos.matcha.test/a.jpg", "https://", "javascript:alert(1)", "https://user@photos.matcha.test/a.jpg")
        bad.forEach { url ->
            assertThatThrownBy { curation.setHeroPhoto(id, url) }.isInstanceOf(IllegalArgumentException::class.java)
        }
        assertThatThrownBy { curation.setDishes(id, listOf(Dish("Bacalhau", 1800, "http://photos.matcha.test/b.jpg"))) }
            .isInstanceOf(IllegalArgumentException::class.java)
    }

    @Test
    fun `a restaurant outside every area can be imported but not published`() {
        val (_, id) = importDraft("Francesinha Porto", ScrapeRows.PORTO)
        curation.setHeroPhoto(id, "https://photos.matcha.test/porto.jpg")
        assertThatThrownBy { curation.publish(id) }
            .isInstanceOf(NotPublishableException::class.java)
            .satisfies({ assertThat((it as NotPublishableException).missing).containsExactly("area") })
    }

    @Test
    fun `a published restaurant closed at the source is closed, announced and hidden`() {
        val (externalId, id) = importDraft()
        publishReady(id)

        val report =
            run(
                ScrapeRows.placeFormat(
                    externalId,
                    "Forno Rossio",
                    scrapedAt = "2026-09-08T11:00:00.000Z",
                    extra =
                        mapOf(
                            "permanentlyClosed" to "True",
                        ),
                ),
            )
        assertThat(report.restaurantsClosed).isEqualTo(1)
        assertThat(status(id)).isEqualTo("closed")
        assertThat(event(id, "restaurant.closed")).contains("\"reason\":\"closed_at_source\"")
        mvc.get("/v1/restaurants/$id") { header("Authorization", token) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `a source change of name or address is applied, recorded and announced`() {
        val (externalId, id) = importDraft()
        publishReady(id)

        val report =
            run(
                ScrapeRows.placeFormat(
                    externalId,
                    "Forno do Rossio",
                    scrapedAt = "2026-09-09T11:00:00.000Z",
                    extra = mapOf("address" to "Praça Dom Pedro IV 2, 1100-200 Lisboa, Portugal"),
                ),
            )
        assertThat(report.changedPlaces).isEqualTo(1)
        assertThat(event(id, "restaurant.updated")).contains("\"changed\":[\"name\",\"address\"]")
        assertThat(
            jdbc.queryForObject("select name from catalog_restaurant where id = ?", String::class.java, id),
        ).isEqualTo("Forno do Rossio")
        assertThat(
            jdbc.queryForObject(
                "select array_to_string(fields, ',') from catalog_restaurant_change where restaurant_id = ? order by id desc limit 1",
                String::class.java,
                id,
            ),
        ).isEqualTo("name,address")
    }

    @Test
    fun `a curator's change survives a re-import of an unchanged source record`() {
        val (externalId, id) = importDraft()
        jdbc.update("update catalog_restaurant set name = 'Forno Rossio by Ana' where id = ?", id)
        run(ScrapeRows.placeFormat(externalId, "Forno Rossio"))
        assertThat(
            jdbc.queryForObject("select name from catalog_restaurant where id = ?", String::class.java, id),
        ).isEqualTo("Forno Rossio by Ana")
    }

    @Test
    fun `a live restaurant not verified for 30 days is flagged for review`() {
        val stale = ScrapeRows.newId()
        val fresh = ScrapeRows.newId()
        run(
            ScrapeRows.placeFormat(stale, "Velho", scrapedAt = "2026-01-05T11:00:00.000Z"),
            ScrapeRows.placeFormat(
                fresh,
                "Novo",
                scrapedAt =
                    java.time.Instant
                        .now()
                        .toString(),
            ),
        )
        val staleId = restaurantId(stale)
        val freshId = restaurantId(fresh)
        publishReady(staleId)
        publishReady(freshId)

        freshness.flagUnverified()

        val flagged =
            jdbc.queryForList(
                "select id from catalog_restaurant where review_due and id in (?, ?)",
                UUID::class.java,
                staleId,
                freshId,
            )
        assertThat(flagged).containsExactly(staleId)
    }

    @Test
    fun `curator tags describe the restaurant at the next read`() {
        val (_, id) = importDraft()
        curation.setTags(id, listOf("italian", "pizza", "fine-dining"))
        publishReady(id)
        mvc
            .get("/v1/restaurants/$id") { header("Authorization", token) }
            .andExpect {
                jsonPath("$.cuisine_line") { value("Italian · Pizza") }
                jsonPath("$.category") { value("Fine dining") }
            }.matchesContract()
    }

    @Test
    fun `areas list Lisbon's parishes with place counts, nearest first`() {
        val (_, id) = importDraft("Contagem", ScrapeRows.BELEM_TOWER)
        val before =
            jdbc.queryForObject(
                "select count(*) from catalog_restaurant where area_id = 'belem' and status = 'live'",
                Int::class.java,
            )!!
        publishReady(id)

        mvc
            .get("/v1/areas") {
                header("Authorization", token)
                param("lat", ScrapeRows.BELEM_TOWER.first.toString())
                param("lng", ScrapeRows.BELEM_TOWER.second.toString())
            }.andExpect {
                status { isOk() }
                jsonPath("$.length()") { value(24) }
                jsonPath("$[0].id") { value("belem") }
                jsonPath("$[0].city") { value("Lisbon") }
                jsonPath("$[0].distance_m") { value(0) }
                jsonPath("$[0].place_count") { value(before + 1) }
            }.matchesContract()

        mvc
            .get("/v1/areas") { header("Authorization", token) }
            .andExpect {
                jsonPath("$[0].id") { value("ajuda") }
                jsonPath("$[0].distance_m") { doesNotExist() }
            }.matchesContract()
    }

    @Test
    fun `areas need both coordinates or neither`() {
        mvc
            .get("/v1/areas") {
                header("Authorization", token)
                param("lat", "38.7")
            }.andExpect {
                status { isBadRequest() }
                jsonPath("$.code") { value("invalid_request") }
            }.matchesContract()
    }

    @Test
    fun `tags are Matcha's vocabulary`() {
        mvc
            .get("/v1/tags") { header("Authorization", token) }
            .andExpect {
                status { isOk() }
                jsonPath("$[?(@.slug == 'portuguese')].kind") { value("cuisine") }
                jsonPath("$[?(@.slug == 'fine-dining')].kind") { value("category") }
            }.matchesContract()
    }

    @Test
    fun `catalog endpoints need a token`() {
        mvc.get("/v1/tags").andExpect { status { isUnauthorized() } }.matchesContract()
    }

    @Test
    fun `restaurant events reach Kafka within the outbox window`() {
        val (_, id) = importDraft()
        publishReady(id)
        curation.pause(id)
        assertThat(
            records.find(Topic.CATALOG.address, Duration.ofSeconds(30)) {
                it.key() == id.toString() &&
                    it.value().contains("restaurant.updated")
            },
        ).isNotNull
        assertThat(status(id)).isEqualTo("paused")
    }
}
