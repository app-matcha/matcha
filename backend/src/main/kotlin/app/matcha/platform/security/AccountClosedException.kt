package app.matcha.platform.security

/** The caller's profile was deleted or merged into another, so their token no longer opens it. */
class AccountClosedException : RuntimeException("This account was deleted or merged into another account")
