package app.matcha.lists.domain

enum class ListKind(
    val value: String,
) {
    RANKED("ranked"),
    TAGGED("tagged"),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}
