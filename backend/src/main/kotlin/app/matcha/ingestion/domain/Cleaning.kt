package app.matcha.ingestion.domain

object Cleaning {
    private val weekdays = listOf("monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday")
    private val range =
        Regex("""^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\s+to\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?$""")
    private val price = Regex("""^€\s*(\d+)(?:\s*to\s*(\d+))?\s*(\+)?$""")
    private const val DAY = 1440

    fun text(value: String?): String? =
        value
            ?.replace(Regex("[\\u200e\\u200f\\u202a-\\u202e]"), "")
            ?.replace(Regex("\\s+"), " ")
            ?.trim()
            ?.takeIf { it.isNotEmpty() && it != "None" && it != "null" }

    fun address(value: String?): String? = text(value)?.removeSuffix(", Portugal")

    fun phone(
        unformatted: String?,
        formatted: String?,
    ): String? {
        val raw = text(unformatted) ?: text(formatted) ?: return null
        val digits = raw.filter { it.isDigit() || it == '+' }
        return when {
            digits.startsWith("+") && digits.length in 8..16 -> digits
            digits.startsWith("00") && digits.length in 9..17 -> "+" + digits.drop(2)
            digits.length == 9 && digits.first() in "29" -> "+351$digits"
            else -> null
        }
    }

    fun website(value: String?): String? = text(value)?.takeIf { it.startsWith("https://") || it.startsWith("http://") }

    fun rating(value: String?): Double? = text(value)?.toDoubleOrNull()?.takeIf { it in 0.0..5.0 }?.let { Math.round(it * 10) / 10.0 }

    fun coordinate(value: Double): Double = Math.round(value * 1e7) / 1e7

    fun count(value: String?): Int? = text(value)?.toDoubleOrNull()?.toInt()?.takeIf { it >= 0 }

    fun priceLevel(value: String?): Int? {
        val match = price.matchEntire(normalise(text(value) ?: return null)) ?: return null
        val low = match.groupValues[1].toInt()
        val high = match.groupValues[2].toIntOrNull()
        val plus = match.groupValues[3].isNotEmpty()
        val typical = if (plus || high == null) low.toDouble() else (low + high) / 2.0
        return when {
            plus && low >= 50 -> 4
            typical <= 15 -> 1
            typical <= 30 -> 2
            typical <= 50 -> 3
            else -> 4
        }
    }

    fun hours(days: List<Pair<String, List<String>>>): List<SourceHours>? {
        val byDay = days.associate { (day, hours) -> weekdays.indexOf(day.trim().lowercase()) + 1 to hours }
        if (byDay.keys != (1..7).toSet()) return null
        return byDay.entries.sortedBy { it.key }.flatMap { (weekday, hours) ->
            hours
                .flatMap { it.split(",") }
                .map { normalise(it) }
                .filter { it.isNotEmpty() && it != "closed" }
                .mapNotNull { text -> if (isEmptyRange(text)) null else interval(weekday, text) ?: return null }
        }
    }

    private fun interval(
        weekday: Int,
        text: String,
    ): SourceHours? {
        if (text == "open 24 hours") return SourceHours(weekday, 0, DAY)
        val match = range.matchEntire(text) ?: return null
        val (h1, m1, ap1, h2, m2, ap2) = match.destructured
        val closes = minute(h2.toInt(), m2.toIntOrNull() ?: 0, ap2.ifEmpty { null }) ?: return null
        val opens =
            if (ap1.isNotEmpty() || ap2.isEmpty()) {
                minute(h1.toInt(), m1.toIntOrNull() ?: 0, ap1.ifEmpty { null })
            } else {
                listOf("am", "pm")
                    .mapNotNull { minute(h1.toInt(), m1.toIntOrNull() ?: 0, it) }
                    .minByOrNull { Math.floorMod(closes - it, DAY).let { d -> if (d == 0) DAY else d } }
            } ?: return null
        val end = if (closes == 0) DAY else closes
        if (opens == end) return null
        return SourceHours(weekday, opens, end)
    }

    private fun isEmptyRange(text: String): Boolean {
        val match = range.matchEntire(text) ?: return false
        val (h1, m1, ap1, h2, m2, ap2) = match.destructured
        return h1 == h2 && m1 == m2 && (ap1 == ap2 || ap1.isEmpty())
    }

    private fun minute(
        hour: Int,
        minute: Int,
        meridiem: String?,
    ): Int? {
        if (minute !in 0..59) return null
        val h =
            when (meridiem) {
                null -> hour.takeIf { it in 0..24 }?.let { if (it == 24) 0 else it }
                else -> hour.takeIf { it in 1..12 }?.let { (it % 12) + if (meridiem == "pm") 12 else 0 }
            } ?: return null
        return h * 60 + minute
    }

    private fun normalise(value: String): String =
        value
            .replace('\u202F', ' ')
            .replace('\u00A0', ' ')
            .replace('\u2009', ' ')
            .replace(Regex("\\s*[–—-]\\s*"), " to ")
            .replace(Regex("\\s+"), " ")
            .trim()
            .lowercase()
}
