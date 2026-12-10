package app.matcha.platform.web

import app.matcha.platform.security.AccountRequiredException
import jakarta.servlet.http.HttpServletResponse
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ProblemDetail
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import tools.jackson.databind.json.JsonMapper
import java.net.URI

class NotFoundException(
    message: String,
) : RuntimeException(message)

@RestControllerAdvice
class Problems {
    @ExceptionHandler(AccountRequiredException::class)
    fun accountRequired(e: AccountRequiredException) = problem(HttpStatus.FORBIDDEN, "account_required", e.message)

    @ExceptionHandler(NotFoundException::class)
    fun notFound(e: NotFoundException) = problem(HttpStatus.NOT_FOUND, "not_found", e.message)

    companion object {
        fun problem(
            status: HttpStatus,
            code: String,
            detail: String?,
        ): ProblemDetail =
            ProblemDetail.forStatus(status).apply {
                type = URI.create("urn:matcha:problem:$code")
                this.detail = detail
                setProperty("code", code)
            }

        fun writer(
            mapper: JsonMapper,
            status: HttpStatus,
            code: String,
            detail: String,
        ): (HttpServletResponse) -> Unit {
            val body = mapper.writeValueAsBytes(problem(status, code, detail))
            return { response ->
                response.status = status.value()
                response.contentType = MediaType.APPLICATION_PROBLEM_JSON_VALUE
                response.outputStream.write(body)
            }
        }
    }
}
