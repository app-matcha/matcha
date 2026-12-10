package app.matcha.catalog.domain

import java.net.URI

object BookingLinks {
    const val THE_FORK = "thefork"

    private val hosts = Regex("""^(www\.)?thefork\.(pt|com|es|fr|it|co\.uk|de|nl|be|ch|at|se|dk|com\.au|com\.br)$""")

    fun normalise(url: String): String {
        val uri = runCatching { URI(url.trim()) }.getOrNull()
        require(
            uri != null &&
                uri.scheme == "https" &&
                uri.userInfo == null &&
                uri.port == -1 &&
                uri.host?.lowercase()?.let(hosts::matches) == true &&
                (uri.rawPath?.length ?: 0) > 1,
        ) { "Booking links must be https links to a restaurant page on TheFork" }
        return URI("https", uri.host.lowercase(), uri.rawPath, null).toASCIIString()
    }
}
