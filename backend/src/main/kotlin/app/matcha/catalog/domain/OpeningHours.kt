package app.matcha.catalog.domain

import java.time.ZonedDateTime

data class OpeningInterval(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
) {
    init {
        require(weekday in 1..7) { "weekday must be 1 to 7" }
        require(opensMinute in 0 until MINUTES_PER_DAY) { "opensMinute must be within the day" }
        require(closesMinute in 1..MINUTES_PER_DAY) { "closesMinute must be within the day" }
    }

    val overnight: Boolean get() = closesMinute <= opensMinute

    companion object {
        const val MINUTES_PER_DAY = 1440

        fun format(minute: Int): String = "%02d:%02d".format(minute / 60, minute % 60)
    }
}

data class OpeningHours(
    val intervals: List<OpeningInterval>,
) {
    val isKnown: Boolean get() = intervals.isNotEmpty()

    fun closesAt(at: ZonedDateTime): Int? {
        val weekday = at.dayOfWeek.value
        val yesterday = if (weekday == 1) 7 else weekday - 1
        val minute = at.toLocalTime().toSecondOfDay() / 60
        return intervals
            .mapNotNull { interval ->
                when {
                    interval.weekday == weekday &&
                        !interval.overnight &&
                        minute >= interval.opensMinute &&
                        minute < interval.closesMinute -> interval.closesMinute
                    interval.weekday == weekday && interval.overnight && minute >= interval.opensMinute -> interval.closesMinute
                    interval.weekday == yesterday && interval.overnight && minute < interval.closesMinute -> interval.closesMinute
                    else -> null
                }
            }.firstOrNull()
    }

    fun isOpen(at: ZonedDateTime) = closesAt(at) != null

    fun isOpenLate(at: ZonedDateTime): Boolean {
        val weekday = at.dayOfWeek.value
        val yesterday = if (weekday == 1) 7 else weekday - 1
        val minute = at.toLocalTime().toSecondOfDay() / 60
        return intervals.any {
            (it.weekday == weekday && (it.overnight || it.closesMinute >= LATE_MINUTE)) ||
                (it.weekday == yesterday && it.overnight && minute < it.closesMinute)
        }
    }

    companion object {
        private const val LATE_MINUTE = 23 * 60

        fun closingLabel(minute: Int): String = OpeningInterval.format(minute % OpeningInterval.MINUTES_PER_DAY)
    }
}
