package app.matcha.ingestion

import app.matcha.ingestion.domain.Cleaning
import app.matcha.ingestion.domain.Merging
import app.matcha.ingestion.domain.SourceHours
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.Tagging
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.time.Instant

class CleaningTest {
    private val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")

    private fun everyDay(hours: String) = week.map { it to listOf(hours) }

    @Test
    fun `reads both scraper formats for opening hours`() {
        assertThat(Cleaning.hours(everyDay("12 to 3\u202FPM, 7 to 11\u202FPM"))?.take(2))
            .containsExactly(SourceHours(1, 720, 900), SourceHours(1, 1140, 1380))
        assertThat(Cleaning.hours(everyDay("6\u202FPM–2\u202FAM"))?.first()).isEqualTo(SourceHours(1, 1080, 120))
        assertThat(Cleaning.hours(everyDay("7:30\u202FPM to 12\u202FAM"))?.first()).isEqualTo(SourceHours(1, 1170, 1440))
        assertThat(Cleaning.hours(everyDay("10 to 6\u202FPM"))?.first()).isEqualTo(SourceHours(1, 600, 1080))
        assertThat(Cleaning.hours(everyDay("Open 24 hours"))?.first()).isEqualTo(SourceHours(1, 0, 1440))
    }

    @Test
    fun `closed days have no intervals and a missing day means hours are unknown`() {
        val withClosedMonday = listOf("Monday" to listOf("Closed")) + week.drop(1).map { it to listOf("12–3\u202FPM") }
        assertThat(Cleaning.hours(withClosedMonday)?.map { it.weekday }).containsExactly(2, 3, 4, 5, 6, 7)
        assertThat(Cleaning.hours(listOf("Monday" to listOf("7:30–11\u202FPM")))).isNull()
        assertThat(Cleaning.hours(everyDay("whenever"))).isNull()
        assertThat(Cleaning.hours(everyDay("12 to 12\u202FPM, 7 to 11\u202FPM"))?.first()).isEqualTo(SourceHours(1, 1140, 1380))
    }

    @Test
    fun `price ranges become a level from 1 to 4`() {
        assertThat(listOf("€5–10", "€10–15", "€15–20", "€20–40", "€25–50", "€50+", "€100+").map(Cleaning::priceLevel))
            .containsExactly(1, 1, 2, 2, 3, 4, 4)
        assertThat(Cleaning.priceLevel("$222")).isNull()
        assertThat(Cleaning.priceLevel(null)).isNull()
    }

    @Test
    fun `phones, websites and text are cleaned`() {
        assertThat(Cleaning.phone(null, "+351 912 302 220")).isEqualTo("+351912302220")
        assertThat(Cleaning.phone(null, "21 342 0607")).isEqualTo("+351213420607")
        assertThat(Cleaning.phone(null, "n/a")).isNull()
        assertThat(Cleaning.website("www.example.pt")).isNull()
        assertThat(Cleaning.text("\u200E  Kokko \n ")).isEqualTo("Kokko")
        assertThat(
            Cleaning.address("R. Costa Pinto 84, 2770-046 Paço de Arcos, Portugal"),
        ).isEqualTo("R. Costa Pinto 84, 2770-046 Paço de Arcos")
    }

    @Test
    fun `google categories and list names suggest Matcha tags`() {
        assertThat(Tagging.suggest(listOf("Japanese restaurant", "Sushi restaurant", "Restaurant"), "asian"))
            .containsExactly("asian", "japanese", "sushi")
        assertThat(Tagging.suggest(listOf("Tennis club"), null)).isEmpty()
    }

    @Test
    fun `duplicates merge into the newest, most complete record`() {
        val base =
            SourcePlace(
                externalId = "ChIJx",
                name = "Old name",
                address = null,
                phone = "+351213420607",
                website = null,
                lat = 38.7,
                lng = -9.1,
                countryCode = "PT",
                priceLevel = null,
                rating = 4.5,
                reviewCount = null,
                hours = null,
                tagSlugs = listOf("italian"),
                permanentlyClosed = false,
                scrapedAt = Instant.parse("2026-09-01T00:00:00Z"),
            )
        val newer =
            base.copy(
                name = "New name",
                address = "Rua A 1",
                phone = null,
                priceLevel = 2,
                tagSlugs = listOf("pizza"),
                scrapedAt = Instant.parse("2026-09-07T00:00:00Z"),
            )
        val merged = Merging.merge(listOf(base, newer))
        assertThat(merged.name).isEqualTo("New name")
        assertThat(merged.address).isEqualTo("Rua A 1")
        assertThat(merged.phone).isEqualTo("+351213420607")
        assertThat(merged.priceLevel).isEqualTo(2)
        assertThat(merged.tagSlugs).containsExactly("italian", "pizza")
    }

    @Test
    fun `the newest known closure flag wins`() {
        val place =
            SourcePlace(
                externalId = "ChIJy",
                name = "Reaberto",
                address = null,
                phone = null,
                website = null,
                lat = 38.7,
                lng = -9.1,
                countryCode = "PT",
                priceLevel = null,
                rating = null,
                reviewCount = null,
                hours = null,
                tagSlugs = emptyList(),
                permanentlyClosed = true,
                scrapedAt = Instant.parse("2026-09-01T00:00:00Z"),
            )
        val reopened = place.copy(permanentlyClosed = false, scrapedAt = Instant.parse("2026-09-07T00:00:00Z"))
        val unknown = place.copy(permanentlyClosed = null, scrapedAt = Instant.parse("2026-09-08T00:00:00Z"))
        assertThat(Merging.merge(listOf(place, reopened, unknown)).permanentlyClosed).isFalse
    }
}
