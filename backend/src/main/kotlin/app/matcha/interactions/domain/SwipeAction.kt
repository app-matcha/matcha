package app.matcha.interactions.domain

enum class SwipeAction(
    val value: String,
) {
    LIKE("like"),
    SKIP("skip"),
    SAVE("save"),
    ;

    companion object {
        fun fromValue(value: String) = entries.firstOrNull { it.value == value }
    }
}
