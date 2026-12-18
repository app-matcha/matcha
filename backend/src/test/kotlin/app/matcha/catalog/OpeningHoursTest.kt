package app.matcha.catalog

import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.time.ZoneId
import java.time.ZonedDateTime

class OpeningHoursTest {
    private val lisbon = ZoneId.of("Europe/Lisbon")

    private val hours =
        OpeningHours(
            listOf(
                OpeningInterval(weekday = 1, opensMinute = 12 * 60, closesMinute = 15 * 60),
                OpeningInterval(weekday = 1, opensMinute = 19 * 60, closesMinute = 23 * 60),
                OpeningInterval(weekday = 5, opensMinute = 20 * 60, closesMinute = 2 * 60),
                OpeningInterval(weekday = 7, opensMinute = 0, closesMinute = 1440),
            ),
        )

    private fun moment(
        day: Int,
        hour: Int,
        minute: Int = 0,
    ) = ZonedDateTime.of(2026, 12, 6 + day, hour, minute, 0, 0, lisbon)

    @Test
    fun `open within an interval and closed between them`() {
        assertThat(hours.closesAt(moment(day = 1, hour = 13))).isEqualTo(15 * 60)
        assertThat(hours.isOpen(moment(day = 1, hour = 16))).isFalse
        assertThat(hours.closesAt(moment(day = 1, hour = 22, minute = 59))).isEqualTo(23 * 60)
        assertThat(hours.isOpen(moment(day = 1, hour = 23))).isFalse
    }

    @Test
    fun `an interval past midnight stays open into the next day`() {
        assertThat(hours.closesAt(moment(day = 5, hour = 23))).isEqualTo(2 * 60)
        assertThat(hours.closesAt(moment(day = 6, hour = 1, minute = 30))).isEqualTo(2 * 60)
        assertThat(hours.isOpen(moment(day = 6, hour = 2))).isFalse
    }

    @Test
    fun `open all day closes at midnight`() {
        assertThat(hours.closesAt(moment(day = 7, hour = 0))).isEqualTo(1440)
        assertThat(OpeningHours.closingLabel(1440)).isEqualTo("00:00")
        assertThat(OpeningInterval.format(1440)).isEqualTo("24:00")
    }

    @Test
    fun `unknown hours are never open`() {
        assertThat(OpeningHours(emptyList()).isKnown).isFalse
        assertThat(OpeningHours(emptyList()).isOpen(moment(day = 1, hour = 13))).isFalse
    }
}
