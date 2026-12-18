package app.matcha.catalog

import app.matcha.catalog.api.PlaceDetailsCommand
import app.matcha.catalog.application.PlaceDetailsImport
import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.support.IntegrationTest
import app.matcha.support.TestPhotos
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir
import org.springframework.beans.factory.annotation.Autowired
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

    @Test
    fun `price range, menu, booking link, menu photos and dishes come from the scrape and the photos file`(
        @TempDir dir: Path,
    ) {
        val withLink = ScrapeRows.newId()
        val viaGoogle = ScrapeRows.newId()
        val rows =
            listOf(
                ScrapeRows.placeFormat(
                    withLink,
                    "Booked Place",
                    extra =
                        mapOf(
                            "menu" to "http://booked.example/menu",
                            "tableReservationLinks" to
                                """[{"name":"zenchef.com","url":"https://bookings.zenchef.com/results?rid=7&utm_source=google"}]""",
                        ),
                ),
                ScrapeRows.placeFormat(
                    viaGoogle,
                    "Google Booked Place",
                    extra =
                        mapOf(
                            "tableReservationProviders" to
                                """[{"name":"UMAI Restaurant Solutions","reserveTableUrl":"https://www.google.com/maps/reserve/v/dine/c/abc?gei=x"}]""",
                        ),
                ),
            )
        val csv = ScrapeRows.csv(rows)
        import.run("google", "test", format.read(StringReader(csv)))
        val file = dir.resolve("maps.csv").also { Files.writeString(it, csv) }
        val photos =
            dir.resolve("photos.csv").also {
                Files.writeString(
                    it,
                    """
                    place_id,kind,name,url
                    $withLink,photo,,https://photos.example/front.jpg
                    $withLink,menu,,https://photos.example/menu.jpg
                    $withLink,dish,Lobster rice,https://photos.example/lobster.jpg
                    """.trimIndent(),
                )
            }
        val command =
            PlaceDetailsCommand(
                details,
                json,
                org.springframework.context.support
                    .GenericApplicationContext(),
            )

        details.run(command.read("google", file, command.photos(photos)))

        val restaurant = { id: String ->
            jdbc.queryForMap(
                "select id, price_range, menu_url, booking_url, booking_provider, hero_photo_url from catalog_restaurant where external_id = ?",
                id,
            )
        }
        val booked = restaurant(withLink)
        assertThat(booked["price_range"]).isEqualTo("€20–40")
        assertThat(booked["menu_url"]).isEqualTo("http://booked.example/menu")
        assertThat(booked["booking_url"]).isEqualTo("https://bookings.zenchef.com/results?rid=7")
        assertThat(booked["booking_provider"]).isEqualTo("Zenchef")
        assertThat(booked["hero_photo_url"]).isEqualTo("https://photos.test/google/$withLink")
        assertThat(jdbc.queryForList("select url from catalog_menu_photo where restaurant_id = ?", String::class.java, booked["id"]))
            .containsExactly("https://photos.test/google/$withLink-menu-1")
        assertThat(jdbc.queryForMap("select name, photo_url from catalog_dish where restaurant_id = ?", booked["id"]))
            .containsEntry("name", "Lobster rice")
            .containsEntry("photo_url", "https://photos.test/google/$withLink-dish-1")
        val google = restaurant(viaGoogle)
        assertThat(google["booking_url"]).isEqualTo("https://www.google.com/maps/reserve/v/dine/c/abc")
        assertThat(google["booking_provider"]).isEqualTo("UMAI")
    }

    @Test
    fun `a re-import copies only photos that are new or changed`(
        @TempDir dir: Path,
    ) {
        val id = ScrapeRows.newId()
        val scrape = { inside: String ->
            ScrapeRows.csv(
                listOf(
                    ScrapeRows.placeFormat(
                        id,
                        "Photo Place",
                        extra =
                            mapOf(
                                "imageUrl" to "https://photos.example/front.jpg",
                                "imageUrls" to """["https://photos.example/front.jpg","$inside"]""",
                            ),
                    ),
                ),
            )
        }
        val command =
            PlaceDetailsCommand(
                details,
                json,
                org.springframework.context.support
                    .GenericApplicationContext(),
            )
        val run = { csv: String ->
            val file = dir.resolve("maps.csv").also { Files.writeString(it, csv) }
            details.run(command.read("google", file))
        }
        val copies = { TestPhotos.copied.filter { it.startsWith("google/$id") } }
        val first = scrape("https://photos.example/inside.jpg")
        import.run("google", "test", format.read(StringReader(first)))

        run(first)
        assertThat(copies()).containsExactly("google/$id", "google/$id-1")

        run(first)
        assertThat(copies()).hasSize(2)

        run(scrape("https://photos.example/inside-new.jpg"))
        assertThat(copies()).containsExactly("google/$id", "google/$id-1", "google/$id-1")
        assertThat(
            jdbc.queryForObject("select hero_photo_url from catalog_restaurant where external_id = ?", String::class.java, id),
        ).isEqualTo("https://photos.test/google/$id")
    }
}
