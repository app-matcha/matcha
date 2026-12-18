package app.matcha.catalog.api

import app.matcha.catalog.application.PlaceDetailsRow

/** What a scrape gives the place details import, and the rows it could not read, each with the reason. */
data class PlaceDetailsFile(
    val rows: List<PlaceDetailsRow>,
    val unreadable: List<String>,
)
