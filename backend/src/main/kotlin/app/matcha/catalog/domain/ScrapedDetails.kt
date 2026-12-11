package app.matcha.catalog.domain

object ScrapedDetails {
    private val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
    private val time = Regex("""^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?$""")

    fun priceLevel(text: String?): Int? {
        val low =
            text
                ?.let { Regex("""\d+""").find(it) }
                ?.value
                ?.toInt() ?: return null
        return when {
            low < 10 -> 1
            low < 20 -> 2
            low < 40 -> 3
            else -> 4
        }
    }

    fun hours(days: Map<String, String>): List<OpeningInterval> =
        days.flatMap { (day, text) ->
            val weekday = week.indexOf(day) + 1
            if (weekday == 0) return@flatMap emptyList()
            val clean = text.replace(' ', ' ').replace(' ', ' ').trim()
            if (clean.equals("Open 24 hours", ignoreCase = true)) {
                return@flatMap listOf(OpeningInterval(weekday, 0, OpeningInterval.MINUTES_PER_DAY))
            }
            clean.split(",").mapNotNull { interval(weekday, it.trim()) }
        }

    private fun interval(
        weekday: Int,
        text: String,
    ): OpeningInterval? {
        val parts = text.split(" to ")
        if (parts.size != 2) return null
        val close = time.matchEntire(parts[1].trim()) ?: return null
        val open = time.matchEntire(parts[0].trim()) ?: return null
        val closeMeridiem = close.groupValues[3].ifEmpty { return null }
        val opens = minute(open, open.groupValues[3].ifEmpty { closeMeridiem }) ?: return null
        val closes = minute(close, closeMeridiem)?.let { if (it == 0) OpeningInterval.MINUTES_PER_DAY else it } ?: return null
        if (opens == closes) return null
        return OpeningInterval(weekday, opens, closes)
    }

    private fun minute(
        match: MatchResult,
        meridiem: String,
    ): Int? {
        val hour = match.groupValues[1].toInt()
        val minute = match.groupValues[2].ifEmpty { "0" }.toInt()
        if (hour !in 1..12 || minute !in 0..59) return null
        val hour24 = (hour % 12) + if (meridiem == "PM") 12 else 0
        return hour24 * 60 + minute
    }
}
