package app.matcha.ingestion

import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.SourceRecord
import app.matcha.ingestion.infrastructure.GoogleMapsCsv
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import tools.jackson.databind.json.JsonMapper

class GoogleMapsCsvTest {
    private val format = GoogleMapsCsv(JsonMapper())

    private fun parse(extra: Map<String, String>) =
        format.parse(SourceRecord(ScrapeRows.placeFormat(id = ScrapeRows.newId(), title = "Some Place", extra = extra)))

    @Test
    fun `a row whose JSON or date cannot be read is rejected with the reason`() {
        assertThat(parse(mapOf("location" to "{lat: nope"))).isEqualTo(Parsed.Rejected("invalid_location"))
        assertThat(parse(mapOf("categories" to "Pizza, Restaurant"))).isEqualTo(Parsed.Rejected("invalid_categories"))
        assertThat(parse(mapOf("scrapedAt" to "yesterday"))).isEqualTo(Parsed.Rejected("invalid_scraped_at"))
    }

    @Test
    fun `a good row becomes a place`() {
        assertThat(parse(emptyMap())).isInstanceOf(Parsed.Place::class.java)
    }
}
