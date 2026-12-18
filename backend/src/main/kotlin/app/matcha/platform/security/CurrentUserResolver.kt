package app.matcha.platform.security

import org.springframework.context.annotation.Configuration
import org.springframework.core.MethodParameter
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.web.bind.support.WebDataBinderFactory
import org.springframework.web.context.request.NativeWebRequest
import org.springframework.web.method.support.HandlerMethodArgumentResolver
import org.springframework.web.method.support.ModelAndViewContainer
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer
import java.util.UUID

/** Lets a controller take the caller as a [CurrentUser] parameter. */
@Configuration(proxyBeanMethods = false)
class CurrentUserResolver :
    HandlerMethodArgumentResolver,
    WebMvcConfigurer {
    override fun addArgumentResolvers(resolvers: MutableList<HandlerMethodArgumentResolver>) {
        resolvers.add(this)
    }

    override fun supportsParameter(parameter: MethodParameter) = parameter.parameterType == CurrentUser::class.java

    override fun resolveArgument(
        parameter: MethodParameter,
        mavContainer: ModelAndViewContainer?,
        webRequest: NativeWebRequest,
        binderFactory: WebDataBinderFactory?,
    ): CurrentUser {
        val token =
            SecurityContextHolder.getContext().authentication as? JwtAuthenticationToken
                ?: error("CurrentUser used on an endpoint without a verified token")
        return fromJwt(token.token)
    }

    /** Reads a [CurrentUser] from a token. */
    companion object {
        /** The user a verified Supabase [jwt] names, with their sign-in providers. */
        fun fromJwt(jwt: Jwt): CurrentUser {
            val metadata = jwt.getClaimAsMap("app_metadata").orEmpty()
            val providers =
                (metadata["providers"] as? Collection<*>).orEmpty().filterIsInstance<String>() +
                    listOfNotNull(metadata["provider"] as? String)
            return CurrentUser(
                id = UUID.fromString(requireNotNull(jwt.subject) { "Token has no subject" }),
                isGuest = jwt.getClaimAsBoolean("is_anonymous") == true,
                providers = providers.toSet(),
            )
        }
    }
}
