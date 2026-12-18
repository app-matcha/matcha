package app.matcha.identity.domain

class UsernameTakenException(
    cause: Throwable,
) : RuntimeException("Username is taken", cause)
