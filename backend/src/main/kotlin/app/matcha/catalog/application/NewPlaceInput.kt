package app.matcha.catalog.application

import app.matcha.catalog.Point

data class NewPlaceInput(
    val name: String,
    val location: Point? = null,
)
