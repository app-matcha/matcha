package app.matcha.lists.domain

enum class ListStatus(
    val value: String,
) {
    DRAFT("draft"),
    LIVE("live"),
    ARCHIVED("archived"),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}
