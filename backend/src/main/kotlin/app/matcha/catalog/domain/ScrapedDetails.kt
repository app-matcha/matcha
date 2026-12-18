package app.matcha.catalog.domain

import app.matcha.catalog.domain.OpeningInterval.Companion.MINUTES_PER_DAY
import app.matcha.catalog.domain.OpeningInterval.Companion.MINUTES_PER_HOUR

object ScrapedDetails {
    private const val HOUR_GROUP = 1
    private const val MINUTE_GROUP = 2
    private const val MERIDIEM_GROUP = 3
    private const val HOURS_PER_MERIDIEM = 12

    // NOTE: under 10 euros is price level 1, under 20 is 2, under 40 is 3, and 40 or more is 4.
    private val PRICE_LEVEL_CEILINGS = listOf(10, 20, 40)

    private val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
    private val time = Regex("""^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?$""")
    private val number = Regex("""\d+""")

    fun priceLevel(text: String?): Int? =
        text
            ?.let { number.find(it) }
            ?.value
            ?.toInt()
            ?.let { low -> PRICE_LEVEL_CEILINGS.count { low >= it } + 1 }

    fun hours(days: Map<String, String>): List<OpeningInterval> = days.flatMap { (day, text) -> dayIntervals(week.indexOf(day) + 1, text) }

    private fun dayIntervals(
        weekday: Int,
        text: String,
    ): List<OpeningInterval> {
        val clean = text.replace(' ', ' ').replace(' ', ' ').trim()
        return when {
            weekday == 0 -> emptyList()
            clean.equals("Open 24 hours", ignoreCase = true) -> listOf(OpeningInterval(weekday, 0, MINUTES_PER_DAY))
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
        val closeMeridiem = close?.groupValues?.get(MERIDIEM_GROUP)?.ifEmpty { null }
        val opens = open?.let { closeMeridiem?.let { meridiem -> minute(open, open.groupValues[MERIDIEM_GROUP].ifEmpty { meridiem }) } }
        val closes = close?.let { closeMeridiem?.let { meridiem -> minute(close, meridiem) } }?.let { if (it == 0) MINUTES_PER_DAY else it }
        if (parts.size != 2 || opens == null || closes == null) return null
        return if (opens == closes) null else OpeningInterval(weekday, opens, closes)
    }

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
