package app.matcha.identity.domain

object ProfileRules {
    private val username = Regex("^[a-z0-9_.]{3,30}$")
    const val MAX_NAME = 50
    const val MAX_AREA_ID = 64
    const val MAX_CRAVINGS = 20
    val priceLevels = 1..4

    fun normaliseUsername(raw: String): String? = raw.trim().lowercase().takeIf { username.matches(it) }

    fun normaliseName(raw: String): String? = raw.trim().takeIf { it.isNotEmpty() && it.length <= MAX_NAME }

    fun normaliseAreaId(raw: String): String? = raw.trim().takeIf { it.isNotEmpty() && it.length <= MAX_AREA_ID }
}
