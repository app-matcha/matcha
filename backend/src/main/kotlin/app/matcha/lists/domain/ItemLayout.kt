package app.matcha.lists.domain

enum class ItemLayout(
    val value: String,
    /** How many photos the app needs to draw a place in this layout. */
    val photos: Int,
) {
    LEAD("lead", 1),
    INSET("inset", 1),
    PAIR("pair", 2),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}
