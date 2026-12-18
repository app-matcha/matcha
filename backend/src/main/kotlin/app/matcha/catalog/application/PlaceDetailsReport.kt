package app.matcha.catalog.application

data class PlaceDetailsReport(
    val rows: Int,
    val unknown: Int,
    val updated: Int,
    val published: Int,
    val alreadyLive: Int,
    val failed: Int,
    val missing: Map<String, Int>,
)
