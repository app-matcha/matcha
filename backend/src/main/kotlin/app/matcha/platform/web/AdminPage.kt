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

data class AdminConfigView(
    val supabaseUrl: String,
    val supabaseAnonKey: String,
)

data class AdminMeView(
    val email: String?,
)

/** The admin page, a static app in resources/admin, and what it needs to sign in. */
@RestController
@Configuration(proxyBeanMethods = false)
class AdminPage(
    private val supabase: SupabaseProperties,
) : WebMvcConfigurer {
    @GetMapping("/v1/admin/config")
    fun config() = AdminConfigView(supabase.url.trimEnd('/'), supabase.anonKey)

    @GetMapping("/v1/admin/me")
    fun currentAdmin(): AdminMeView {
        val token = SecurityContextHolder.getContext().authentication as? JwtAuthenticationToken
        return AdminMeView(token?.token?.getClaimAsString("email"))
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
