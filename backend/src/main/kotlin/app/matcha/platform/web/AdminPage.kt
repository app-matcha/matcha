package app.matcha.platform.web

import app.matcha.platform.security.SupabaseProperties
import org.springframework.context.annotation.Configuration
import org.springframework.http.CacheControl
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry
import org.springframework.web.servlet.config.annotation.ViewControllerRegistry
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer

/** The admin page, a static app in resources/admin, and what it needs to sign in. */
@RestController
@Configuration(proxyBeanMethods = false)
class AdminPage(
    private val supabase: SupabaseProperties,
) : WebMvcConfigurer {
    /** The sign-in settings, public so the page can load them before sign-in. */
    @GetMapping("/v1/admin/config")
    fun config() = AdminConfigView(supabaseUrl = supabase.url.trimEnd('/'), supabaseAnonKey = supabase.anonKey)

    /** The admin the token belongs to; a 403 for anyone else. */
    @GetMapping("/v1/admin/me")
    fun currentAdmin(): AdminMeView {
        val authentication = SecurityContextHolder.getContext().authentication as? JwtAuthenticationToken
        return AdminMeView(email = authentication?.run { token.getClaimAsString("email") })
    }

    override fun addViewControllers(registry: ViewControllerRegistry) {
        registry.addRedirectViewController("/admin", "/admin/")
        registry.addViewController("/admin/").setViewName("forward:/admin/index.html")
    }

    override fun addResourceHandlers(registry: ResourceHandlerRegistry) {
        registry
            .addResourceHandler("/admin/**")
            .addResourceLocations("classpath:/admin/")
            .setCacheControl(CacheControl.noCache())
    }
}
