package app.matcha.ingestion.domain

object Cleaning {
    // NOTE: 7 decimal places is about a centimetre.
    private const val COORDINATE_SCALE = 1e7
    private val INVISIBLE_MARKS = Regex("""[\u200e\u200f\u202a-\u202e]""")
    private val WHITESPACE = Regex("""\s+""")

    fun text(value: String?): String? =
        value
            ?.run {
                replace(
                    INVISIBLE_MARKS,
                    "",
                ).replace(WHITESPACE, " ").trim().takeIf { it.isNotEmpty() && it != "None" && it != "null" }
            }

    fun coordinate(value: Double): Double = Math.round(value * COORDINATE_SCALE) / COORDINATE_SCALE

    fun flag(value: String?): Boolean? =
        when (text(value)?.lowercase()) {
            "true" -> true
            "false" -> false
            else -> null
        }
}
