package app.matcha.platform.web

import app.matcha.platform.errors.ApplicationException
import app.matcha.platform.errors.ConflictException
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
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

    @ExceptionHandler(ApplicationException::class)
    fun problem(e: ApplicationException): ProblemDetail {
        val status =
            when (e) {
                is NotFoundException -> HttpStatus.NOT_FOUND
                is InvalidRequestException -> HttpStatus.BAD_REQUEST
                is ConflictException -> HttpStatus.CONFLICT
            }
        return problem(status, e.code, e.message).apply { e.properties.forEach(::setProperty) }
    }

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
            when (val known = HttpStatus.resolve(status.value())) {
                HttpStatus.BAD_REQUEST -> "invalid_request"
                null -> "error"
                else -> known.name.lowercase()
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
