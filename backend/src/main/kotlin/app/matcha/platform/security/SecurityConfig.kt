package app.matcha.platform.security

import app.matcha.platform.web.Problems
import jakarta.servlet.http.HttpServletResponse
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

/** Every endpoint needs a Supabase token unless it is public, and /v1/admin needs an admin. */
@Configuration(proxyBeanMethods = false)
class SecurityConfig {
    /** Stateless bearer-token security, with problem documents for 401 and 403. */
    @Bean
    fun securityFilterChain(
        http: HttpSecurity,
        mapper: JsonMapper,
        admins: AdminAccess,
        admin: AdminProperties,
    ): SecurityFilterChain {
        val unauthorized =
            Problems.writer(
                mapper = mapper,
                status = HttpStatus.UNAUTHORIZED,
                code = "unauthorized",
                detail = "Missing or invalid token",
            )
        val forbidden = Problems.writer(mapper = mapper, status = HttpStatus.FORBIDDEN, code = "forbidden", detail = "Not allowed")
        http
            .csrf { csrf -> csrf.disable() }
            .cors { cors -> cors.configurationSource(adminAppOnlyCors(admin)) }
            .sessionManagement { sessions -> sessions.sessionCreationPolicy(SessionCreationPolicy.STATELESS) }
            .authorizeHttpRequests { requests ->
                requests
                    .requestMatchers("/health", "/error", "/v1/admin/config")
                    .permitAll()
                    .requestMatchers("/v1/admin/**")
                    .hasRole(AdminAccess.ROLE)
                    .requestMatchers(EndpointRequest.toAnyEndpoint())
                    .permitAll()
                    .anyRequest()
                    .authenticated()
            }.oauth2ResourceServer { server ->
                server.jwt { jwt -> jwt.jwtAuthenticationConverter { token -> admins.authenticate(token) } }
                server.authenticationEntryPoint { _, response, e ->
                    challenge(response, e)
                    unauthorized(response)
                }
                server.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }.exceptionHandling { handling ->
                handling.authenticationEntryPoint { _, response, e ->
                    challenge(response, e)
                    unauthorized(response)
                }
                handling.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }
        return http.build()
    }

    /** Verifies tokens against the keys Supabase publishes. */
    @Bean
    fun jwtDecoder(supabase: SupabaseProperties): JwtDecoder =
        NimbusJwtDecoder
            .withJwkSetUri(supabase.jwksUri)
            .jwsAlgorithms { algorithms ->
                algorithms.add(SignatureAlgorithm.ES256)
                algorithms.add(SignatureAlgorithm.RS256)
            }.build()
            .apply { setJwtValidator(supabaseTokenValidator(supabase)) }

    private fun adminAppOnlyCors(admin: AdminProperties): CorsConfigurationSource {
        // NOTE: only the admin app calls the API from a browser; the iOS app needs no CORS.
        val origins = admin.origins.map { origin -> origin.trim().trimEnd('/') }.filter { origin -> origin.isNotEmpty() }
        val config =
            CorsConfiguration().apply {
                allowedOrigins = origins
                allowedMethods = listOf("GET", "POST", "PUT", "DELETE")
                allowedHeaders = listOf(HttpHeaders.AUTHORIZATION, HttpHeaders.CONTENT_TYPE)
                maxAge = CORS_PREFLIGHT_CACHE_SECONDS
            }
        return UrlBasedCorsConfigurationSource().apply { registerCorsConfiguration("/v1/**", config) }
    }

    private fun challenge(
        response: HttpServletResponse,
        e: AuthenticationException,
    ) {
        val header =
            if (e is OAuth2AuthenticationException) {
                """Bearer error="invalid_token", error_description="The access token is invalid or expired""""
            } else {
                "Bearer"
            }
        response.setHeader(HttpHeaders.WWW_AUTHENTICATE, header)
    }

    /** Builds the token checks. */
    companion object {
        private const val CORS_PREFLIGHT_CACHE_SECONDS = 3600L

        /** Accepts a token only from this Supabase project, unexpired and for signed-in users. */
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
