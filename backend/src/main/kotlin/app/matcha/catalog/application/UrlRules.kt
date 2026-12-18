package app.matcha.catalog.application

import app.matcha.platform.errors.requireValidRequest
import java.net.URI

/** Refuses anything but an absolute http or https URL without credentials in it. */
internal fun requireWebUrl(url: String) {
    val uri = runCatching { URI(url) }.getOrNull()
    requireValidRequest(uri != null && uri.scheme in setOf("https", "http") && !uri.host.isNullOrBlank() && uri.userInfo == null) {
        "Websites must be absolute http or https URLs"
    }
}

/** Refuses anything but an absolute https URL without credentials in it. */
internal fun requireHttpsUrl(url: String) {
    val uri = runCatching { URI(url) }.getOrNull()
    requireValidRequest(uri != null && uri.scheme == "https" && !uri.host.isNullOrBlank() && uri.userInfo == null) {
        "Photo URLs must be absolute https URLs"
    }
}
