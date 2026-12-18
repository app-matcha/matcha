package app.matcha.platform.security

import app.matcha.platform.web.Problems
import jakarta.servlet.http.HttpServletResponse
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.security.autoconfigure.actuate.web.servlet.EndpointRequest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.core.AuthenticationException
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator
import org.springframework.security.oauth2.core.OAuth2AuthenticationException
import org.springframework.security.oauth2.core.OAuth2Error
import org.springframework.security.oauth2.core.OAuth2TokenValidator
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtValidators
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder
import org.springframework.security.web.SecurityFilterChain
import org.springframework.web.cors.CorsConfiguration
import org.springframework.web.cors.CorsConfigurationSource
import org.springframework.web.cors.UrlBasedCorsConfigurationSource
import tools.jackson.databind.json.JsonMapper

@ConfigurationProperties("matcha.supabase")
data class SupabaseProperties(
    val url: String,
    val serviceRoleKey: String = "",
    /** The publishable key; public by design, the admin page signs in with it. */
    val anonKey: String = "",
) {
    val issuer: String get() = "${url.trimEnd('/')}/auth/v1"
    val jwksUri: String get() = "$issuer/.well-known/jwks.json"
}

@Configuration(proxyBeanMethods = false)
class SecurityConfig {
    @Bean
    fun securityFilterChain(
        http: HttpSecurity,
        mapper: JsonMapper,
        admins: AdminAccess,
        admin: AdminProperties,
    ): SecurityFilterChain {
        val unauthorized = Problems.writer(mapper, HttpStatus.UNAUTHORIZED, "unauthorized", "Missing or invalid token")
        val forbidden = Problems.writer(mapper, HttpStatus.FORBIDDEN, "forbidden", "Not allowed")
        http
            .csrf { it.disable() }
            .cors { it.configurationSource(adminCors(admin)) }
            .sessionManagement { it.sessionCreationPolicy(SessionCreationPolicy.STATELESS) }
            .authorizeHttpRequests {
                it
                    .requestMatchers("/health", "/error", "/v1/admin/config")
                    .permitAll()
                    .requestMatchers("/v1/admin/**")
                    .hasRole(AdminAccess.ROLE)
                    .requestMatchers(EndpointRequest.toAnyEndpoint())
                    .permitAll()
                    .anyRequest()
                    .authenticated()
            }.oauth2ResourceServer {
                it.jwt { jwt -> jwt.jwtAuthenticationConverter { admins.authenticate(it) } }
                it.authenticationEntryPoint { _, response, e ->
                    challenge(response, e)
                    unauthorized(response)
                }
                it.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }.exceptionHandling {
                it.authenticationEntryPoint { _, response, e ->
                    challenge(response, e)
                    unauthorized(response)
                }
                it.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }
        return http.build()
    }

    /** Only the admin app calls the API from a browser; the iOS app needs no CORS. */
    private fun adminCors(admin: AdminProperties): CorsConfigurationSource {
        val origins = admin.origins.map { it.trim().trimEnd('/') }.filter { it.isNotEmpty() }
        val config =
            CorsConfiguration().apply {
                allowedOrigins = origins
                allowedMethods = listOf("GET", "POST", "PUT", "DELETE")
                allowedHeaders = listOf(HttpHeaders.AUTHORIZATION, HttpHeaders.CONTENT_TYPE)
                maxAge = 3600
            }
        return UrlBasedCorsConfigurationSource().apply { registerCorsConfiguration("/v1/**", config) }
    }

    @Bean
    fun jwtDecoder(supabase: SupabaseProperties): JwtDecoder =
        NimbusJwtDecoder
            .withJwkSetUri(supabase.jwksUri)
            .jwsAlgorithms {
                it.add(SignatureAlgorithm.ES256)
                it.add(SignatureAlgorithm.RS256)
            }.build()
            .apply { setJwtValidator(supabaseTokenValidator(supabase)) }

    private fun challenge(
        response: HttpServletResponse,
        e: AuthenticationException,
    ) {
        val header =
            if (e is OAuth2AuthenticationException) {
                "Bearer error=\"invalid_token\", error_description=\"The access token is invalid or expired\""
            } else {
                "Bearer"
            }
        response.setHeader(HttpHeaders.WWW_AUTHENTICATE, header)
    }

    companion object {
        fun supabaseTokenValidator(supabase: SupabaseProperties): OAuth2TokenValidator<Jwt> =
            DelegatingOAuth2TokenValidator(
                JwtValidators.createDefaultWithIssuer(supabase.issuer),
                OAuth2TokenValidator { jwt ->
                    if ("authenticated" in jwt.audience.orEmpty()) {
                        OAuth2TokenValidatorResult.success()
                    } else {
                        OAuth2TokenValidatorResult.failure(OAuth2Error("invalid_token", "Wrong audience", null))
                    }
                },
            )
    }
}
