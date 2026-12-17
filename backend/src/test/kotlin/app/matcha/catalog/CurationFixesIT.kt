package app.matcha.catalog

import app.matcha.catalog.api.CurationFixesCommand
import app.matcha.catalog.application.Curation
import app.matcha.catalog.application.CurationFixRow
import app.matcha.catalog.application.CurationFixes
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.support.IntegrationTest
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import java.io.StringReader
import java.nio.file.Files
import java.nio.file.Path
import java.util.UUID

@IntegrationTest
class CurationFixesIT(
    @Autowired val import: PlaceImport,
    @Autowired val format: PlaceFormat,
    @Autowired val curation: Curation,
    @Autowired val fixes: CurationFixes,
    @Autowired val jdbc: JdbcTemplate,
) {
    private fun draft(
        name: String,
        price: Int?,
    ): Pair<UUID, String> {
        val externalId = ScrapeRows.newId()
        import.run("google", "test", format.read(StringReader(ScrapeRows.csv(listOf(ScrapeRows.placeFormat(externalId, name, SPOT))))))
        val id = jdbc.queryForObject("select id from catalog_restaurant where external_id = ?", UUID::class.java, externalId)!!
        jdbc.update("delete from catalog_restaurant_tag where restaurant_id = ?", id)
        curation.setInfo(id, RestaurantInfo("Avenida Brasília, 1400-038 Lisboa", null, null, price))
        curation.setHours(id, (1..7).map { OpeningInterval(it, 720, 900) })
        curation.setHeroPhoto(id, "https://photos.matcha.test/$id.jpg")
        return id to externalId
    }

    private fun status(id: UUID) = jdbc.queryForObject("select status from catalog_restaurant where id = ?", String::class.java, id)

    @Test
    fun `a fix fills the missing cuisine, price and name, and publishes the place`(
        @TempDir dir: Path,
    ) {
        val (noCuisine, externalId) = draft("Fix Cuisine,", price = 2)
        val (noPrice, _) = draft("Fix Price", price = null)
        jdbc.update(
            "insert into catalog_restaurant_tag (restaurant_id, tag_id) select ?, id from catalog_tag where slug = 'portuguese'",
            noPrice,
        )
        val file =
            dir.resolve("fixes.csv").also {
                Files.writeString(
                    it,
                    "restaurant,name,cuisine,price_level,publish\n$externalId,Fix Cuisine,seafood,,yes\n$noPrice,,,2,yes\n",
                )
            }
        val command =
            CurationFixesCommand(
                fixes,
                org.springframework.context.support
                    .GenericApplicationContext(),
            )

        val report = fixes.run(command.read(file))

        assertThat(report.changed).isEqualTo(2)
        assertThat(report.published).isEqualTo(2)
        assertThat(report.failed).isEmpty()
        assertThat(status(noCuisine)).isEqualTo("live")
        assertThat(status(noPrice)).isEqualTo("live")
        assertThat(jdbc.queryForObject("select name from catalog_restaurant where id = ?", String::class.java, noCuisine))
            .isEqualTo("Fix Cuisine")
    }

    @Test
    fun `a place that is still incomplete or a cuisine that does not exist is reported, and the rest go on`() {
        val (incomplete, _) = draft("Fix Incomplete", price = null)
        val (good, _) = draft("Fix Good", price = 3)

        val report =
            fixes.run(
                listOf(
                    CurationFixRow(incomplete.toString(), cuisine = "portuguese", publish = true),
                    CurationFixRow("no-such-place", cuisine = "portuguese"),
                    CurationFixRow(good.toString(), cuisine = "not-a-cuisine", publish = true),
                    CurationFixRow(good.toString(), cuisine = "italian", publish = true),
                ),
            )

        assertThat(report.unknownRestaurants).containsExactly("no-such-place")
        assertThat(report.failed).containsOnlyKeys(incomplete.toString(), good.toString())
        assertThat(report.published).isEqualTo(1)
        assertThat(status(incomplete)).isEqualTo("draft")
        assertThat(status(good)).isEqualTo("live")
    }

    // NOTE: published places join every deck around them, so these sit more than 2 km from other tests' places.
    private companion object {
        val SPOT = 38.7480 to -9.1150
    }
}
