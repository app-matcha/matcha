package app.matcha.catalog.application

data class HighlightReport(
    val rows: Int,
    val hot: Int,
    val new: Int,
    val unknownRestaurants: List<String>,
    val invalidKinds: List<String>,
)
