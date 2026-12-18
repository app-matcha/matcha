package app.matcha.catalog.domain

import java.time.ZonedDateTime

/** A place's opening intervals across the week; empty when the hours are not known. */
@JvmInline
value class OpeningHours(
    val intervals: List<OpeningInterval>,
) {
    val isKnown: Boolean get() = intervals.isNotEmpty()

    /** The minute of the day the place closes, when it is open [at]; past midnight counts from the day it opened. */
    fun closesAt(at: ZonedDateTime): Int? {
        val weekday = at.dayOfWeek.value
        val yesterday = if (weekday == 1) OpeningInterval.DAYS_PER_WEEK else weekday - 1
        val minute = at.toLocalTime().toSecondOfDay() / SECONDS_PER_MINUTE
        return intervals
            .mapNotNull { interval ->
                when {
                    interval.weekday == weekday &&
                        !interval.isOvernight &&
                        minute >= interval.opensMinute &&
                        minute < interval.closesMinute -> interval.closesMinute

                    interval.weekday == weekday && interval.isOvernight && minute >= interval.opensMinute -> interval.closesMinute

                    interval.weekday == yesterday && interval.isOvernight && minute < interval.closesMinute -> interval.closesMinute

                    else -> null
                }
            }.firstOrNull()
    }

    fun isOpen(at: ZonedDateTime): Boolean = closesAt(at) != null

    companion object {
        private const val SECONDS_PER_MINUTE = 60

        fun closingLabel(minute: Int): String = OpeningInterval.format(minute % OpeningInterval.MINUTES_PER_DAY)
    }
}
