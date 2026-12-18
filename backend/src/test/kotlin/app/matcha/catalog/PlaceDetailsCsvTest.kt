package app.matcha.catalog

import app.matcha.catalog.api.PlaceDetailsCsv
import app.matcha.ingestion.ScrapeRows
import app.matcha.platform.csv.CsvFormatException
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test
import tools.jackson.databind.json.JsonMapper
import java.io.StringReader

class PlaceDetailsCsvTest {
    private val csv = PlaceDetailsCsv(JsonMapper())

    @Test
    fun `a scrape saved with a byte order mark before its place id column keeps all its rows`() {
        val id = ScrapeRows.newId()
        val file = "\uFEFFplaceId,title,address\n$id,Marked Place,Rua A 1\n"

        val read = csv.read(PlaceSources.GOOGLE, StringReader(file))

        assertThat(read.rows.map { it.externalId }).containsExactly(id)
        assertThat(read.unreadable).isEmpty()
    }

    @Test
    fun `a row whose JSON column is not JSON is left out and reported`() {
        val good = ScrapeRows.newId()
        val bad = ScrapeRows.newId()
        val file =
            ScrapeRows.csv(
                listOf(
                    ScrapeRows.placeFormat(good, "Good Place"),
                    ScrapeRows.placeFormat(bad, "Bad Place", extra = mapOf("openingHours" to "[{not json")),
                ),
            )

        val read = csv.read(PlaceSources.GOOGLE, StringReader(file))

        assertThat(read.rows.map { it.externalId }).containsExactly(good)
        assertThat(read.unreadable).singleElement().asString().startsWith("$bad: openingHours is not JSON")
    }

    @Test
    fun `a photos file with a link that is not https is refused whole`() {
        val file = "place_id,kind,name,url\nChIJ1,photo,,https://photos.example/a.jpg\nChIJ1,photo,,http://photos.example/b.jpg\n"

        assertThatThrownBy { csv.photos(StringReader(file)) }
            .isInstanceOf(CsvFormatException::class.java)
            .hasMessageContaining("photo row 2")
    }
}
