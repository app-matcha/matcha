package app.matcha.ingestion.domain

object Cleaning {
    fun text(value: String?): String? =
        value
            ?.replace(Regex("[\\u200e\\u200f\\u202a-\\u202e]"), "")
            ?.replace(Regex("\\s+"), " ")
            ?.trim()
            ?.takeIf { it.isNotEmpty() && it != "None" && it != "null" }

    fun coordinate(value: Double): Double = Math.round(value * 1e7) / 1e7

    fun flag(value: String?): Boolean? =
        when (text(value)?.lowercase()) {
            "true" -> true
            "false" -> false
            else -> null
        }
}
