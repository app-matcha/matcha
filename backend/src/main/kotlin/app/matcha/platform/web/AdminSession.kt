package app.matcha.platform.web

import app.matcha.platform.security.SupabaseProperties
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

/** What the admin app (its own repo, app-matcha/admin) needs to sign in, and who is signed in. */
@RestController
class AdminSession(
    private val supabase: SupabaseProperties,
) {
    /** The sign-in settings, public so the app can load them before sign-in. */
    @GetMapping("/v1/admin/config")
    fun config() = AdminConfigView(supabaseUrl = supabase.url.trimEnd('/'), supabaseAnonKey = supabase.anonKey)

    /** The admin the token belongs to; a 403 for anyone else. */
    @GetMapping("/v1/admin/me")
    fun currentAdmin(): AdminMeView {
        val authentication = SecurityContextHolder.getContext().authentication as? JwtAuthenticationToken
        return AdminMeView(email = authentication?.run { token.getClaimAsString("email") })
    }
}
