package app.matcha.platform.web

import app.matcha.platform.security.SupabaseProperties
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

data class AdminConfigView(
    val supabaseUrl: String,
    val supabaseAnonKey: String,
)

data class AdminMeView(
    val email: String?,
)

/** What the admin app (its own repo, app-matcha/admin) needs to sign in, and who is signed in. */
@RestController
class AdminSession(
    private val supabase: SupabaseProperties,
) {
    @GetMapping("/v1/admin/config")
    fun config() = AdminConfigView(supabase.url.trimEnd('/'), supabase.anonKey)

    @GetMapping("/v1/admin/me")
    fun me(): AdminMeView {
        val token = SecurityContextHolder.getContext().authentication as? JwtAuthenticationToken
        return AdminMeView(token?.token?.getClaimAsString("email"))
    }
}
