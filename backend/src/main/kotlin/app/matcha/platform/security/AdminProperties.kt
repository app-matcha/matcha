package app.matcha.platform.security

import org.springframework.boot.context.properties.ConfigurationProperties

/**
 * Who can use the /v1/admin endpoints: the accounts whose email is listed. The admin app is
 * served from its own domain, so its origins are allowed to call the API from a browser.
 */
@ConfigurationProperties("matcha.admin")
data class AdminProperties(
    /** The admin emails; case and surrounding spaces do not matter. */
    val emails: List<String> = emptyList(),
    /** The admin app's origins (scheme, host and port) that may call /v1 with CORS. */
    val origins: List<String> = emptyList(),
)
