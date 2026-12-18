package app.matcha.catalog

import java.util.UUID

/** A place that could go in a deck, with only what ranking needs. */
data class CardCandidate(
    /** The restaurant. */
    val id: UUID,
    /** From the point asked for, or null when an area was asked for. */
    val distanceM: Int?,
    /** How far outside the asked area the place is, or null when it is inside or no area was asked for. */
    val awayM: Int?,
    /** Whether it is open now, or null when its hours are not known. */
    val isOpenNow: Boolean?,
)
