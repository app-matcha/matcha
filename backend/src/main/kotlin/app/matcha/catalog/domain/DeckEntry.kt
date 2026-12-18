package app.matcha.catalog.domain

import java.util.UUID

/** A place a deck query found, with how far it is from the point or area asked for. */
data class DeckEntry(
    val id: UUID,
    val distanceM: Int?,
    val awayM: Int?,
)
