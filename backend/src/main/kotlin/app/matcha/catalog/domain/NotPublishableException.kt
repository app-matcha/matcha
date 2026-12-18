package app.matcha.catalog.domain

class NotPublishableException(
    val missing: List<String>,
) : RuntimeException("Missing ${missing.joinToString(", ")}")
