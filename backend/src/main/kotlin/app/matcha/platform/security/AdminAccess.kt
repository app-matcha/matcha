package app.matcha.platform.security

import org.springframework.security.core.GrantedAuthority
import org.springframework.security.core.authority.SimpleGrantedAuthority
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.stereotype.Component

/** Decides who is an admin, from the email on their token. */
@Component
class AdminAccess(
    properties: AdminProperties,
) {
    private val emails =
        properties.emails
            .map { it.trim().lowercase() }
            .filter { it.isNotEmpty() }
            .toSet()

    /** Whether [jwt] belongs to a signed-in account whose email is an admin email. */
    fun isAdmin(jwt: Jwt): Boolean {
        if (jwt.getClaimAsBoolean("is_anonymous") == true) return false
        val email = jwt.getClaimAsString("email") ?: return false
        return email.trim().lowercase() in emails
    }

    /** The authentication for [jwt], with the admin role when [isAdmin]. */
    fun authenticate(jwt: Jwt): JwtAuthenticationToken {
        val authorities: List<GrantedAuthority> = if (isAdmin(jwt)) listOf(SimpleGrantedAuthority("ROLE_$ROLE")) else emptyList()
        return JwtAuthenticationToken(jwt, authorities, jwt.subject.orEmpty())
    }

    /** Names the admin role. */
    companion object {
        /** The role the /v1/admin endpoints need. */
        const val ROLE = "ADMIN"
    }
}
