package app.matcha.catalog.domain

import java.time.Instant
import java.util.UUID

/** Which live places a deck may show: in an area or near a point, minus [excluded], matching every filter. */
data class DeckQuery(
    val areaId: String?,
    val near: GeoPoint?,
    val radiusM: Double?,
    val limit: Int,
    val excluded: Set<UUID>,
    val prices: Set<Int> = emptySet(),
    val dietary: Set<String> = emptySet(),
    /** With [areaId]: the places outside that area instead, nearest to it first. */
    val isBeyondArea: Boolean = false,
    val only: Set<UUID>? = null,
    /** Keep only places open at this moment, in their own city's time. */
    val openAt: Instant? = null,
    /** Keep only places open late on the day of this moment, in their own city's time. */
    val lateOn: Instant? = null,
)
