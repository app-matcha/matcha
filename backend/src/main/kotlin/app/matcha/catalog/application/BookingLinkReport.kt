package app.matcha.catalog.application

data class BookingLinkReport(
    val rows: Int,
    val set: Int,
    val removed: Int,
    val unchanged: Int,
    val skippedBlank: Int,
    val unknownRestaurants: List<String>,
    val invalid: List<String>,
)
