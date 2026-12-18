package app.matcha.catalog

import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.ScrapedDetails
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class ScrapedDetailsTest {
    @Test
    fun `price ranges become levels`() {
        assertThat(listOf("€5–10", "€10–15", "€15–35", "€20–40", "€25–50", "€50+", "", null).map(ScrapedDetails::priceLevel))
            .containsExactly(1, 2, 2, 3, 3, 4, null, null)
    }

    @Test
    fun `opening hours become intervals`() {
        val hours =
            ScrapedDetails.hours(
                mapOf(
                    "Monday" to "12 to 3 PM, 7 to 11 PM",
                    "Tuesday" to "12 PM to 12 AM",
                    "Wednesday" to "6 PM to 2 AM",
                    "Thursday" to "Closed",
                    "Friday" to "Open 24 hours",
                    "Saturday" to "12:30 to 3:30 PM",
                ),
            )
        assertThat(hours).containsExactly(
            OpeningInterval(weekday = 1, opensMinute = 720, closesMinute = 900),
            OpeningInterval(weekday = 1, opensMinute = 1140, closesMinute = 1380),
            OpeningInterval(weekday = 2, opensMinute = 720, closesMinute = 1440),
            OpeningInterval(weekday = 3, opensMinute = 1080, closesMinute = 120),
            OpeningInterval(weekday = 5, opensMinute = 0, closesMinute = 1440),
            OpeningInterval(weekday = 6, opensMinute = 750, closesMinute = 930),
        )
    }
}
