package app.matcha.platform.errors

/** The input is valid but clashes with the current state, such as a taken username. */
class ConflictException(
    code: String,
    message: String,
    properties: Map<String, Any> = emptyMap(),
    cause: Throwable? = null,
) : ApplicationException(code, message, properties, cause)
