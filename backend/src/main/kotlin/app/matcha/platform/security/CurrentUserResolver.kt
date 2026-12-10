package app.matcha.platform.security

import org.springframework.context.annotation.Configuration
import org.springframework.core.MethodParameter
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken
import org.springframework.web.bind.support.WebDataBinderFactory
import org.springframework.web.context.request.NativeWebRequest
import org.springframework.web.method.support.HandlerMethodArgumentResolver
import org.springframework.web.method.support.ModelAndViewContainer
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer
import java.util.UUID

/** Lets a controller method take a [CurrentUser] parameter. */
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
        return fromClaims(requireNotNull(token.token.subject) { "Token has no subject" }, token.token.getClaimAsBoolean("is_anonymous"))
    }

    companion object {
        fun fromClaims(
            subject: String,
            isAnonymous: Boolean?,
        ) = CurrentUser(id = UUID.fromString(subject), isGuest = isAnonymous == true)
    }
}
