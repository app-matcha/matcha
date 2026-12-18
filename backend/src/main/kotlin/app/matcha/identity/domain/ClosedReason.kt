package app.matcha.identity.domain

enum class ClosedReason(
    val value: String,
) {
    DELETED("deleted"),
    MERGED("merged"),
}
