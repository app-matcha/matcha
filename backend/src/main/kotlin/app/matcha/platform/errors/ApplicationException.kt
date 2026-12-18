package app.matcha.platform.errors

/**
 * A failure the caller caused or can act on, named by a stable [code]. It says nothing about HTTP: the web layer
 * picks the status from the subclass.
 */
sealed class ApplicationException(
    /** The code the app acts on, such as `not_found` or `username_taken`. */
    val code: String,
    message: String,
    /** Extra members of the problem body, such as what is missing. */
    val properties: Map<String, Any> = emptyMap(),
    cause: Throwable? = null,
) : RuntimeException(message, cause)
