package app.matcha.catalog.application

data class AdminHours(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
)
