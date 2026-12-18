package app.matcha.catalog.domain

enum class RestaurantStatus(
    val value: String,
) {
    DRAFT("draft"),
    LIVE("live"),
    PAUSED("paused"),
    CLOSED("closed"),
    ;

    companion object {
        fun fromValue(value: String) = entries.first { it.value == value }
    }
}
