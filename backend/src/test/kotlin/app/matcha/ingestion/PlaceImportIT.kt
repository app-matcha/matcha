package app.matcha.ingestion

import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import java.io.StringReader
import java.time.Duration

@IntegrationTest
class PlaceImportIT(
    @Autowired val import: PlaceImport,
    @Autowired val format: PlaceFormat,
    @Autowired val records: KafkaRecords,
    @Autowired val jdbc: JdbcTemplate,
) {
    private fun run(rows: List<Map<String, String>>) = import.run("google", "test", format.read(StringReader(ScrapeRows.csv(rows))))

    @Test
    fun `the same place from both scraper formats becomes one restaurant with merged fields`() {
        val id = ScrapeRows.newId()
        val report =
            run(
                listOf(
                    ScrapeRows.listFormat(id, "Trattoria Rossio"),
                    ScrapeRows.placeFormat(id, "Trattoria Rossio"),
                    ScrapeRows.listFormat(id, "Trattoria Rossio", extra = mapOf("category" to "fish")),
                ),
            )
        assertThat(report.rows).isEqualTo(3)
        assertThat(report.duplicatesMerged).isEqualTo(2)
        assertThat(report.restaurantsCreated).isEqualTo(1)

        val row =
            jdbc.queryForMap(
                "select phone, website, price_level, review_count, status from catalog_restaurant where external_id = ?",
                id,
            )
        assertThat(row)
            .containsEntry("phone", "+351213420607")
            .containsEntry("website", "https://example.pt/")
            .containsEntry("price_level", 2)
            .containsEntry("review_count", 812)
            .containsEntry("status", "draft")
        val tags =
            jdbc.queryForList(
                "select t.slug from catalog_restaurant_tag rt join catalog_tag t on t.id = rt.tag_id " +
                    "join catalog_restaurant r on r.id = rt.restaurant_id where r.external_id = ? order by t.slug",
                String::class.java,
                id,
            )
        assertThat(tags).containsExactly("italian", "pizza", "seafood")
        assertThat(jdbc.queryForObject("select jsonb_array_length(record) from ingestion_place where external_id = ?", Int::class.java, id))
            .isEqualTo(3)
    }

    @Test
    fun `importing the same file twice changes nothing the second time`() {
        val rows = listOf(ScrapeRows.placeFormat(ScrapeRows.newId(), "Uma"), ScrapeRows.placeFormat(ScrapeRows.newId(), "Duas"))
        val first = run(rows)
        val second = run(rows)
        assertThat(first.newPlaces).isEqualTo(2)
        assertThat(first.restaurantsCreated).isEqualTo(2)
        assertThat(second.newPlaces).isZero
        assertThat(second.changedPlaces).isZero
        assertThat(second.restaurantsCreated).isZero
        assertThat(second.restaurantsUpdated).isZero
        val ids = rows.map { it.getValue("placeId") }
        assertThat(
            jdbc.queryForObject(
                "select count(*) from catalog_restaurant where external_id in (?, ?)",
                Int::class.java,
                *ids.toTypedArray(),
            ),
        ).isEqualTo(2)
    }

    @Test
    fun `an older scrape never overwrites a newer one`() {
        val id = ScrapeRows.newId()
        run(listOf(ScrapeRows.placeFormat(id, "Nome Novo", scrapedAt = "2026-09-10T00:00:00.000Z")))
        val report = run(listOf(ScrapeRows.placeFormat(id, "Nome Antigo", scrapedAt = "2026-09-01T00:00:00.000Z")))
        assertThat(report.changedPlaces).isZero
        assertThat(
            jdbc.queryForObject("select name from catalog_restaurant where external_id = ?", String::class.java, id),
        ).isEqualTo("Nome Novo")
    }

    @Test
    fun `a later scrape that lacks a field keeps the stored value, and an undated scrape never wins`() {
        val id = ScrapeRows.newId()
        run(listOf(ScrapeRows.placeFormat(id, "Completo")))
        val later = run(listOf(ScrapeRows.listFormat(id, "Completo", scrapedAt = "2026-09-15T00:00:00.000Z")))
        assertThat(later.changedPlaces).isOne
        run(listOf(ScrapeRows.placeFormat(id, "Sem data", scrapedAt = "")))

        val row = jdbc.queryForMap("select name, price_level, review_count, phone from catalog_restaurant where external_id = ?", id)
        assertThat(row)
            .containsEntry("name", "Completo")
            .containsEntry("price_level", 2)
            .containsEntry("review_count", 812)
            .containsEntry("phone", "+351213420607")
    }

    @Test
    fun `rows without an id or a location are rejected and places abroad stay out of the catalog`() {
        val abroad = ScrapeRows.newId()
        val report =
            run(
                listOf(
                    mapOf("title" to "Sem id", "location" to """{"lat":38.7,"lng":-9.1}"""),
                    ScrapeRows.placeFormat(ScrapeRows.newId(), "Sem sítio", extra = mapOf("location" to "")),
                    ScrapeRows.placeFormat(abroad, "Le Bistrot", at = 48.8566 to 2.3522, extra = mapOf("countryCode" to "FR")),
                ),
            )
        assertThat(report.rejected).containsEntry("no_place_id", 1).containsEntry("no_location", 1)
        assertThat(report.outsideCountries).isEqualTo(1)
        assertThat(jdbc.queryForObject("select count(*) from ingestion_place where external_id = ?", Int::class.java, abroad)).isOne
        assertThat(jdbc.queryForObject("select count(*) from catalog_restaurant where external_id = ?", Int::class.java, abroad)).isZero
    }

    @Test
    fun `a place closed before it was ever imported is kept raw but never becomes a restaurant`() {
        val id = ScrapeRows.newId()
        val report = run(listOf(ScrapeRows.placeFormat(id, "Fechado", extra = mapOf("permanentlyClosed" to "True"))))
        assertThat(report.skippedClosed).isOne
        assertThat(jdbc.queryForObject("select count(*) from catalog_restaurant where external_id = ?", Int::class.java, id)).isZero
    }

    @Test
    fun `new and changed places are announced on the ingestion topic`() {
        val id = ScrapeRows.newId()
        run(listOf(ScrapeRows.placeFormat(id, "Anunciado")))
        run(listOf(ScrapeRows.placeFormat(id, "Anunciado", scrapedAt = "2026-09-20T00:00:00.000Z", extra = mapOf("price" to "€50+"))))

        val key = "google:$id"
        val imported = records.awaitEvent(Topic.INGESTION.address, key, "place.imported")
        val changed = records.awaitEvent(Topic.INGESTION.address, key, "place.changed")
        assertThat(Contracts.validateEvent(imported)).isEmpty()
        assertThat(Contracts.validateEvent(changed)).isEmpty()
        assertThat(changed).contains("\"changed\":[\"price_level\"]", "\"external_id\":\"$id\"", "\"source\":\"google\"")
        assertThat(records.find(Topic.CATALOG.address, Duration.ofSeconds(2)) { it.value().contains(id) }).isNull()
    }
}
