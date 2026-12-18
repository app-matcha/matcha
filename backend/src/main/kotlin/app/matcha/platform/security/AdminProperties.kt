package app.matcha.platform.security

import org.springframework.boot.context.properties.ConfigurationProperties

/** Who can use the admin page and the /v1/admin endpoints: the accounts whose email is listed. */
@ConfigurationProperties("matcha.admin")
data class AdminProperties(
    /** The admin emails; case and surrounding spaces do not matter. */
    val emails: List<String> = emptyList(),
)
