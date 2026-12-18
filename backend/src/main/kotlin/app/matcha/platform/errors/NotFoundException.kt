package app.matcha.platform.errors

/** The thing asked for does not exist, or the caller may not know that it does. */
class NotFoundException(
    message: String,
) : ApplicationException("not_found", message)
