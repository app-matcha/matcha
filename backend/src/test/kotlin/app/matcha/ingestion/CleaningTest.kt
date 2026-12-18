package app.matcha.ingestion

import app.matcha.catalog.ImportedField
import app.matcha.ingestion.domain.Cleaning
import app.matcha.ingestion.domain.Merging
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.Tagging
import app.matcha.ingestion.domain.changedSince
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.time.Instant

class CleaningTest {
    private val base =
        SourcePlace(
            externalId = "ChIJx",
            name = "Old name",
            lat = 38.7,
            lng = -9.1,
            countryCode = "PT",
            tagSlugs = listOf("italian"),
            isPermanentlyClosed = false,
            isTemporarilyClosed = null,
            scrapedAt = Instant.parse("2026-09-01T00:00:00Z"),
        )

    @Test
    fun `text, coordinates and flags are cleaned`() {
        assertThat(Cleaning.text("  Café‎   Lisboa ")).isEqualTo("Café Lisboa")
        assertThat(Cleaning.text("None")).isNull()
        assertThat(Cleaning.coordinate(38.71390004999)).isEqualTo(38.7139)
        assertThat(Cleaning.flag("True")).isTrue
        assertThat(Cleaning.flag("false")).isFalse
        assertThat(Cleaning.flag("")).isNull()
    }

    @Test
    fun `google categories and list names suggest Matcha tags`() {
        assertThat(Tagging.suggest(listOf("Japanese restaurant", "Sushi restaurant", "Restaurant"), "asian"))
            .containsExactly("asian", "japanese", "sushi")
        assertThat(Tagging.suggest(listOf("Tennis club"), null)).isEmpty()
    }

    @Test
    fun `duplicates merge into the newest record`() {
        val newer =
            base.copy(
                name = "New name",
                countryCode = null,
                tagSlugs = listOf("pizza"),
                scrapedAt = Instant.parse("2026-09-07T00:00:00Z"),
            )
        val merged = Merging.merge(listOf(base, newer))
        assertThat(merged.name).isEqualTo("New name")
        assertThat(merged.countryCode).isEqualTo("PT")
        assertThat(merged.tagSlugs).containsExactly("italian", "pizza")
    }

    @Test
    fun `the newest known closure flags win`() {
        val closed = base.copy(isPermanentlyClosed = true, isTemporarilyClosed = true)
        val reopened =
            base.copy(
                isPermanentlyClosed = false,
                isTemporarilyClosed = false,
                scrapedAt = Instant.parse("2026-09-07T00:00:00Z"),
            )
        val unknown = base.copy(isPermanentlyClosed = null, isTemporarilyClosed = null, scrapedAt = Instant.parse("2026-09-08T00:00:00Z"))
        val merged = Merging.merge(listOf(closed, reopened, unknown))
        assertThat(merged.isPermanentlyClosed).isFalse
        assertThat(merged.isTemporarilyClosed).isFalse
    }

    @Test
    fun `a temporary closure counts as a change`() {
        assertThat(base.copy(isTemporarilyClosed = true).changedSince(base)).containsExactly(ImportedField.TEMPORARILY_CLOSED)
        assertThat(base.copy(isTemporarilyClosed = false).changedSince(base)).isEmpty()
    }
}
