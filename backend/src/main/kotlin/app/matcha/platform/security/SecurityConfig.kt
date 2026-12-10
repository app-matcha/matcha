package app.matcha.platform.security

import app.matcha.platform.web.Problems
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.http.HttpStatus
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator
import org.springframework.security.oauth2.core.OAuth2Error
import org.springframework.security.oauth2.core.OAuth2TokenValidator
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.jwt.JwtDecoder
import org.springframework.security.oauth2.jwt.JwtValidators
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder
import org.springframework.security.web.SecurityFilterChain
import tools.jackson.databind.json.JsonMapper

@ConfigurationProperties("matcha.supabase")
data class SupabaseProperties(
    /** Project URL, for example https://abcd.supabase.co, or http://127.0.0.1:54331 for `supabase start`. */
    val url: String,
) {
    val issuer: String get() = "${url.trimEnd('/')}/auth/v1"
    val jwksUri: String get() = "$issuer/.well-known/jwks.json"
}

/**
 * Every endpoint needs a Supabase access token, guest sessions included,
 * except the ones listed as open here. Tokens are verified locally against
 * Supabase's JWKS (ADR-0005); the API never calls Supabase per request.
 */
@Configuration(proxyBeanMethods = false)
class SecurityConfig {
    @Bean
    fun securityFilterChain(
        http: HttpSecurity,
        mapper: JsonMapper,
    ): SecurityFilterChain {
        val unauthorized = Problems.writer(mapper, HttpStatus.UNAUTHORIZED, "unauthorized", "Missing or invalid token")
        val forbidden = Problems.writer(mapper, HttpStatus.FORBIDDEN, "forbidden", "Not allowed")
        http
            .csrf { it.disable() }
            .sessionManagement { it.sessionCreationPolicy(SessionCreationPolicy.STATELESS) }
            .authorizeHttpRequests {
                it
                    .requestMatchers("/health", "/actuator/**", "/error")
                    .permitAll()
                    .anyRequest()
                    .authenticated()
            }.oauth2ResourceServer {
                it.jwt { }
                it.authenticationEntryPoint { _, response, _ -> unauthorized(response) }
                it.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }.exceptionHandling {
                it.authenticationEntryPoint { _, response, _ -> unauthorized(response) }
                it.accessDeniedHandler { _, response, _ -> forbidden(response) }
            }
        return http.build()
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

    companion object {
        /** Issuer, expiry and audience checks for Supabase access tokens. */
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
