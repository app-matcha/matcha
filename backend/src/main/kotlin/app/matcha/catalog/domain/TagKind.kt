package app.matcha.catalog.domain

enum class TagKind(
    val value: String,
) {
    CUISINE("cuisine"),
    CATEGORY("category"),
    VIBE("vibe"),
    DIETARY("dietary"),
    OCCASION("occasion"),
    REVIEW("review"),
    ;

    companion object {
        fun fromValue(value: String) = entries.first { it.value == value }
    }
}
