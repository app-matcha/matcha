package app.matcha.catalog

import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.time.ZoneId
import java.time.ZonedDateTime

class OpeningHoursTest {
    private val lisbon = ZoneId.of("Europe/Lisbon")

    private fun at(
        day: Int,
        hour: Int,
        minute: Int = 0,
    ) = ZonedDateTime.of(2026, 12, 6 + day, hour, minute, 0, 0, lisbon)

    private val hours =
        OpeningHours(
            listOf(
                OpeningInterval(1, 12 * 60, 15 * 60),
                OpeningInterval(1, 19 * 60, 23 * 60),
                OpeningInterval(5, 20 * 60, 2 * 60),
                OpeningInterval(7, 0, 1440),
            ),
        )

    @Test
    fun `open within an interval and closed between them`() {
        assertThat(hours.closesAt(at(1, 13))).isEqualTo(15 * 60)
        assertThat(hours.isOpen(at(1, 16))).isFalse
        assertThat(hours.closesAt(at(1, 22, 59))).isEqualTo(23 * 60)
        assertThat(hours.isOpen(at(1, 23))).isFalse
    }

    @Test
    fun `an interval past midnight stays open into the next day`() {
        assertThat(hours.closesAt(at(5, 23))).isEqualTo(2 * 60)
        assertThat(hours.closesAt(at(6, 1, 30))).isEqualTo(2 * 60)
        assertThat(hours.isOpen(at(6, 2))).isFalse
    }

    @Test
    fun `open all day closes at midnight`() {
        assertThat(hours.closesAt(at(7, 0))).isEqualTo(1440)
        assertThat(OpeningHours.closingLabel(1440)).isEqualTo("00:00")
        assertThat(OpeningInterval.format(1440)).isEqualTo("24:00")
    }

    @Test
    fun `unknown hours are never open`() {
        assertThat(OpeningHours(emptyList()).isKnown).isFalse
        assertThat(OpeningHours(emptyList()).isOpen(at(1, 13))).isFalse
    }
}
