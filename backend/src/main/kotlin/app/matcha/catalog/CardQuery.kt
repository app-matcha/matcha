package app.matcha.catalog

import java.util.UUID

/** What a deck asks the catalog for: where to look, what to leave out and which filters to apply. */
data class CardQuery(
    /** The area to look in, or null to look around [near]. */
    val areaId: String?,
    /** The point to measure distance from, or null when an area is asked for. */
    val near: Point?,
    /** How far from [near] to look, in meters, or null for no limit. */
    val radiusM: Double?,
    /** The most candidates to return. */
    val limit: Int,
    /** Places the person should not see again. */
    val excluded: Set<UUID>,
    /** Price levels to keep; empty keeps every level. */
    val prices: Set<Int> = emptySet(),
    /** Diets every place must cater for, by the tag that marks them. */
    val dietary: Set<String> = emptySet(),
    /** Keep only places open now. */
    val isOpenNow: Boolean = false,
    /** Keep only places open late tonight. */
    val isLateNight: Boolean = false,
    /** With [areaId]: the places outside that area instead, nearest to it first. */
    val isBeyondArea: Boolean = false,
    /** When set, only these places can be candidates. */
    val only: Set<UUID>? = null,
)
