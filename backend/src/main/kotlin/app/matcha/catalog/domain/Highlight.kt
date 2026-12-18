package app.matcha.catalog.domain

/** A curator's mark that a place is hot or new. New users see marked places first; the app never shows the mark. */
enum class Highlight(
    val value: String,
) {
    HOT("hot"),
    NEW("new"),
    ;

    companion object {
        fun fromValue(value: String): Highlight? = entries.firstOrNull { it.value == value.trim().lowercase() }
    }
}
