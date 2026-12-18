package app.matcha.platform.security

import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.security.core.GrantedAuthority
import org.springframework.security.core.authority.SimpleGrantedAuthority
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.stereotype.Component

/**
 * Who can use the /v1/admin endpoints: the accounts whose email is listed. The admin app is
 * served from its own domain, so its origins are allowed to call the API from a browser.
 */
@ConfigurationProperties("matcha.admin")
data class AdminProperties(
    val emails: List<String> = emptyList(),
    val origins: List<String> = emptyList(),
)

@Component
class AdminAccess(
    properties: AdminProperties,
) {
    private val emails =
        properties.emails
            .map { it.trim().lowercase() }
            .filter { it.isNotEmpty() }
            .toSet()

    fun isAdmin(jwt: Jwt): Boolean {
        if (jwt.getClaimAsBoolean("is_anonymous") == true) return false
        val email = jwt.getClaimAsString("email")?.trim()?.lowercase() ?: return false
        return email in emails
    }

    fun authenticate(jwt: Jwt): JwtAuthenticationToken {
        val authorities: List<GrantedAuthority> = if (isAdmin(jwt)) listOf(SimpleGrantedAuthority("ROLE_$ROLE")) else emptyList()
        return JwtAuthenticationToken(jwt, authorities, jwt.subject.orEmpty())
    }

    companion object {
        const val ROLE = "ADMIN"
    }
}
