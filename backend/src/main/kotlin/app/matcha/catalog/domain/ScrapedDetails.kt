package app.matcha.catalog.domain

import app.matcha.catalog.domain.OpeningInterval.Companion.MINUTES_PER_DAY
import app.matcha.catalog.domain.OpeningInterval.Companion.MINUTES_PER_HOUR

object ScrapedDetails {
    private const val HOUR_GROUP = 1
    private const val MINUTE_GROUP = 2
    private const val MERIDIEM_GROUP = 3
    private const val HOURS_PER_MERIDIEM = 12
    private const val NARROW_NO_BREAK_SPACE = '\u202F'
    private const val THIN_SPACE = '\u2009'

    // NOTE: under 10 euros is price level 1, under 20 is 2, under 40 is 3, and 40 or more is 4.
    private val PRICE_LEVEL_CEILINGS = listOf(10, 20, 40)

    private val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
    private val time = Regex("""^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?$""")
    private val number = Regex("""\d+""")

    fun priceLevel(text: String?): Int? {
        val match = text?.let(number::find) ?: return null
        val low = match.value.toInt()
        return PRICE_LEVEL_CEILINGS.count { low >= it } + 1
    }

    fun hours(days: Map<String, String>): List<OpeningInterval> = days.flatMap { (day, text) -> dayIntervals(week.indexOf(day) + 1, text) }

    private fun dayIntervals(
        weekday: Int,
        text: String,
    ): List<OpeningInterval> {
        val clean = text.replace(oldChar = NARROW_NO_BREAK_SPACE, newChar = ' ').replace(oldChar = THIN_SPACE, newChar = ' ').trim()
        return when {
            weekday == 0 -> emptyList()

            clean.equals(
                "Open 24 hours",
                ignoreCase = true,
            ) -> listOf(OpeningInterval(weekday = weekday, opensMinute = 0, closesMinute = MINUTES_PER_DAY))

            else -> clean.split(",").mapNotNull { interval(weekday, it.trim()) }
        }
    }

    private fun interval(
        weekday: Int,
        text: String,
    ): OpeningInterval? {
        val parts = text.split(" to ").map { time.matchEntire(it.trim()) }
        val open = parts.first()
        val close = parts.getOrNull(1)
        val closeMeridiem = close?.meridiem()
        if (parts.size != 2 || open == null || closeMeridiem == null) return null
        val opens = minute(match = open, meridiem = open.meridiem() ?: closeMeridiem)
        val closes = minute(match = close, meridiem = closeMeridiem)?.let { if (it == 0) MINUTES_PER_DAY else it }
        return if (opens == null || closes == null || opens == closes) {
            null
        } else {
            OpeningInterval(weekday = weekday, opensMinute = opens, closesMinute = closes)
        }
    }

    private fun MatchResult.meridiem(): String? = groupValues[MERIDIEM_GROUP].ifEmpty { null }

    private fun minute(
        match: MatchResult,
        meridiem: String,
    ): Int? {
        val hour = match.groupValues[HOUR_GROUP].toInt()
        val minute = match.groupValues[MINUTE_GROUP].ifEmpty { "0" }.toInt()
        if (hour !in 1..HOURS_PER_MERIDIEM || minute !in 0 until MINUTES_PER_HOUR) return null
        val hour24 = hour % HOURS_PER_MERIDIEM + if (meridiem == "PM") HOURS_PER_MERIDIEM else 0
        return hour24 * MINUTES_PER_HOUR + minute
    }
}
