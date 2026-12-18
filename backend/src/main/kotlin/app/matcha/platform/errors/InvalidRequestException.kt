package app.matcha.platform.errors

/** The input breaks a rule; [code] is `invalid_request` unless the app needs to tell this case apart. */
class InvalidRequestException(
    message: String,
    code: String = INVALID_REQUEST,
    cause: Throwable? = null,
) : ApplicationException(code = code, message = message, cause = cause) {
    private companion object {
        const val INVALID_REQUEST = "invalid_request"
    }
}
