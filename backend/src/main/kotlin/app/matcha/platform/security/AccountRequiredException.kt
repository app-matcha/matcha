package app.matcha.platform.security

/** A guest asked for something only an account can do. */
class AccountRequiredException : RuntimeException("This action needs an account")
