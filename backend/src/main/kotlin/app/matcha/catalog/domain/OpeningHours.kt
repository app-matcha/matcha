package app.matcha.catalog.domain

import java.time.ZonedDateTime

data class OpeningInterval(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
) {
    init {
        require(weekday in 1..DAYS_PER_WEEK) { "weekday must be 1 to $DAYS_PER_WEEK" }
        require(opensMinute in 0 until MINUTES_PER_DAY) { "opensMinute must be within the day" }
        require(closesMinute in 1..MINUTES_PER_DAY) { "closesMinute must be within the day" }
    }

    val overnight: Boolean get() = closesMinute <= opensMinute

    companion object {
        const val DAYS_PER_WEEK = 7
        const val MINUTES_PER_HOUR = 60
        const val MINUTES_PER_DAY = 24 * MINUTES_PER_HOUR

        fun format(minute: Int): String = "%02d:%02d".format(minute / MINUTES_PER_HOUR, minute % MINUTES_PER_HOUR)
    }
}

data class OpeningHours(
    val intervals: List<OpeningInterval>,
) {
    val isKnown: Boolean get() = intervals.isNotEmpty()

    fun closesAt(at: ZonedDateTime): Int? {
        val weekday = at.dayOfWeek.value
        val yesterday = if (weekday == 1) OpeningInterval.DAYS_PER_WEEK else weekday - 1
        val minute = at.toLocalTime().toSecondOfDay() / SECONDS_PER_MINUTE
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
        val yesterday = if (weekday == 1) OpeningInterval.DAYS_PER_WEEK else weekday - 1
        val minute = at.toLocalTime().toSecondOfDay() / SECONDS_PER_MINUTE
        return intervals.any {
            val lateToday = it.weekday == weekday && (it.overnight || it.closesMinute >= LATE_MINUTE)
            val stillOpenFromYesterday = it.weekday == yesterday && it.overnight && minute < it.closesMinute
            lateToday || stillOpenFromYesterday
        }
    }

    companion object {
        private const val SECONDS_PER_MINUTE = 60
        private const val LATE_MINUTE = 23 * OpeningInterval.MINUTES_PER_HOUR

        fun closingLabel(minute: Int): String = OpeningInterval.format(minute % OpeningInterval.MINUTES_PER_DAY)
    }
}
