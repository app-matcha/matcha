package app.matcha.platform.errors

/** Throws an [InvalidRequestException] with [message] unless [condition] holds. */
inline fun requireValidRequest(
    condition: Boolean,
    message: () -> String,
) {
    if (!condition) throw InvalidRequestException(message())
}
