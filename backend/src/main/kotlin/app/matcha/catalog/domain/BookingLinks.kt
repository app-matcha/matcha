package app.matcha.catalog.domain

import java.net.URI

object BookingLinks {
    private const val SERVME = "servme"

    private val providers =
        mapOf(
            "thefork" to "TheFork",
            "letsumai" to "UMAI",
            "umai" to "UMAI",
            "zenchef" to "Zenchef",
            "dish" to "DISH",
            "opentable" to "OpenTable",
            "sevenrooms" to "SevenRooms",
            "covermanager" to "CoverManager",
            "servmeco" to SERVME,
            "servme" to SERVME,
            "resdiary" to "ResDiary",
            "eveve" to "Eveve",
            "dig-in" to "DIG-IN",
            "wa" to "WhatsApp",
        )
    private val tracking = Regex("""^(utm_[a-z]+|gclid|fbclid|cc)$""")

    /** The link without tracking parameters, or null when [url] is not a plain https link. */
    fun normalise(url: String): String? {
        val uri = runCatching { URI(url.trim()) }.getOrNull()
        val isValid =
            uri != null &&
                uri.scheme == "https" &&
                uri.userInfo == null &&
                uri.port == -1 &&
                !uri.host.isNullOrBlank()
        if (!isValid) return null
        val host = uri.host.lowercase()
        val query =
            uri.rawQuery
                ?.split('&')
                ?.filter { it.isNotEmpty() && !tracking.matches(it.substringBefore('=')) }
                ?.takeIf { it.isNotEmpty() && label(host) != "thefork" }
                ?.joinToString("&", prefix = "?")
                .orEmpty()
        return "https://$host${uri.rawPath.orEmpty().removeSuffix("/")}$query"
    }

    fun provider(url: String): String {
        val host = URI(url).host.lowercase().removePrefix("www.")
        return providers[label(host)] ?: host
    }

    fun providerName(name: String): String = providers[name.lowercase().substringBefore(' ')] ?: name.trim()

    private fun label(host: String) =
        host
            .split('.')
            .dropLast(1)
            .lastOrNull()
            .orEmpty()
}
