package app.matcha.catalog.domain

import java.util.Locale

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

    val isOvernight: Boolean get() = closesMinute <= opensMinute

    companion object {
        const val DAYS_PER_WEEK = 7
        const val MINUTES_PER_HOUR = 60
        const val MINUTES_PER_DAY = 24 * MINUTES_PER_HOUR

        fun format(minute: Int): String = "%02d:%02d".format(Locale.ROOT, minute / MINUTES_PER_HOUR, minute % MINUTES_PER_HOUR)
    }
}
