package app.matcha.catalog

import app.matcha.catalog.api.PlaceDetailsCommand
import app.matcha.catalog.application.PlaceDetailsImport
import app.matcha.catalog.domain.PhotoStore
import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.support.IntegrationTest
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Primary
import org.springframework.jdbc.core.JdbcTemplate
import tools.jackson.databind.json.JsonMapper
import java.io.StringReader
import java.nio.file.Files
import java.nio.file.Path

@IntegrationTest
class PlaceDetailsIT(
    @Autowired val import: PlaceImport,
    @Autowired val format: PlaceFormat,
    @Autowired val details: PlaceDetailsImport,
    @Autowired val json: JsonMapper,
    @Autowired val jdbc: JdbcTemplate,
) {
    @Test
    fun `places with a photo, address, price and hours from the scrape are published, the rest stay drafts`(
        @TempDir dir: Path,
    ) {
        val complete = ScrapeRows.newId()
        val noPhoto = ScrapeRows.newId()
        val rows =
            listOf(
                ScrapeRows.placeFormat(
                    complete,
                    "Complete Place",
                    extra =
                        mapOf(
                            "imageUrl" to "https://photos.example/complete.jpg",
                            "imageUrls" to """["https://photos.example/complete.jpg","https://photos.example/inside.jpg"]""",
                        ),
                ),
                ScrapeRows.placeFormat(noPhoto, "No Photo Place"),
            )
        val csv = ScrapeRows.csv(rows)
        import.run("google", "test", format.read(StringReader(csv)))
        val file = dir.resolve("maps.csv").also { Files.writeString(it, csv) }

        val command =
            PlaceDetailsCommand(
                details,
                json,
                org.springframework.context.support
                    .GenericApplicationContext(),
            )
        val report = details.run(command.read("google", file))

        assertThat(report.published).isEqualTo(1)
        assertThat(report.missing).containsEntry("hero_photo", 1)
        val status = { id: String ->
            jdbc.queryForObject("select status from catalog_restaurant where external_id = ?", String::class.java, id)
        }
        assertThat(status(complete)).isEqualTo("live")
        assertThat(status(noPhoto)).isEqualTo("draft")
        assertThat(
            jdbc.queryForObject("select price_level from catalog_restaurant where external_id = ?", Int::class.java, complete),
        ).isEqualTo(3)
        assertThat(
            jdbc.queryForObject("select hero_photo_url from catalog_restaurant where external_id = ?", String::class.java, complete),
        ).isEqualTo("https://photos.test/google/$complete")
        assertThat(
            jdbc.queryForList(
                "select url from catalog_photo p join catalog_restaurant r on r.id = p.restaurant_id where r.external_id = ?",
                String::class.java,
                complete,
            ),
        ).containsExactly("https://photos.test/google/$complete-1")
        assertThat(details.run(command.read("google", file)).alreadyLive).isEqualTo(1)
    }

    @TestConfiguration
    class Photos {
        @Bean
        @Primary
        fun photoStore() =
            object : PhotoStore {
                override fun copy(
                    key: String,
                    sourceUrl: String,
                ) = "https://photos.test/$key"
            }
    }
}
