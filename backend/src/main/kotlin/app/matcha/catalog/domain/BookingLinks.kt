package app.matcha.catalog.domain

import java.net.URI

object BookingLinks {
    const val THE_FORK = "thefork"

    private val hosts = Regex("""^(www\.)?thefork\.(pt|com)$""")
    private val restaurantPage = Regex("""^/[A-Za-z0-9%._~/-]*-r\d+/?$""")

    fun normalise(url: String): String {
        val uri = runCatching { URI(url.trim()) }.getOrNull()
        require(
            uri != null &&
                uri.scheme == "https" &&
                uri.userInfo == null &&
                uri.port == -1 &&
                uri.host?.lowercase()?.let(hosts::matches) == true &&
                uri.rawPath?.let(restaurantPage::matches) == true,
        ) { "Booking links must be https links to a restaurant page on TheFork" }
        return "https://${uri.host.lowercase()}${uri.rawPath.removeSuffix("/")}"
    }
}
