package app.matcha.platform.web

import app.matcha.platform.security.AccountClosedException
import app.matcha.platform.security.AccountRequiredException
import jakarta.servlet.http.HttpServletResponse
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.HttpStatusCode
import org.springframework.http.MediaType
import org.springframework.http.ProblemDetail
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import org.springframework.web.context.request.WebRequest
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler
import tools.jackson.databind.json.JsonMapper
import java.net.URI

open class ProblemException(
    val status: HttpStatus,
    val code: String,
    message: String,
    /** Extra members of the problem body, such as what is missing. */
    val properties: Map<String, Any> = emptyMap(),
) : RuntimeException(message)

class NotFoundException(
    message: String,
) : ProblemException(HttpStatus.NOT_FOUND, "not_found", message)

class BadRequestException(
    code: String,
    message: String,
) : ProblemException(HttpStatus.BAD_REQUEST, code, message)

class ConflictException(
    code: String,
    message: String,
    properties: Map<String, Any> = emptyMap(),
) : ProblemException(HttpStatus.CONFLICT, code, message, properties)

@RestControllerAdvice
class Problems : ResponseEntityExceptionHandler() {
    @ExceptionHandler(AccountRequiredException::class)
    fun accountRequired(e: AccountRequiredException) = problem(HttpStatus.FORBIDDEN, "account_required", e.message)

    @ExceptionHandler(AccountClosedException::class)
    fun accountClosed(e: AccountClosedException): ResponseEntity<ProblemDetail> =
        ResponseEntity
            .status(HttpStatus.UNAUTHORIZED)
            .header(HttpHeaders.WWW_AUTHENTICATE, "Bearer error=\"invalid_token\"")
            .body(problem(HttpStatus.UNAUTHORIZED, "account_closed", e.message))

    @ExceptionHandler(ProblemException::class)
    fun problem(e: ProblemException) = problem(e.status, e.code, e.message).apply { e.properties.forEach(::setProperty) }

    override fun handleExceptionInternal(
        ex: Exception,
        body: Any?,
        headers: HttpHeaders,
        statusCode: HttpStatusCode,
        request: WebRequest,
    ): ResponseEntity<Any>? {
        val problem = body as? ProblemDetail ?: ProblemDetail.forStatus(statusCode)
        val code = codeFor(statusCode)
        problem.type = URI.create("urn:matcha:problem:$code")
        problem.setProperty("code", code)
        return super.handleExceptionInternal(ex, problem, headers, statusCode, request)
    }

    companion object {
        private fun codeFor(status: HttpStatusCode) =
            when (status.value()) {
                400 -> "invalid_request"
                404 -> "not_found"
                405 -> "method_not_allowed"
                406 -> "not_acceptable"
                415 -> "unsupported_media_type"
                else -> HttpStatus.resolve(status.value())?.name?.lowercase() ?: "error"
            }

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
