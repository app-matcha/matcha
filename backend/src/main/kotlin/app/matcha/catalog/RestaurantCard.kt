package app.matcha.catalog

import java.util.UUID

/** A restaurant as a card in a deck, a list or search results. */
data class RestaurantCard(
    /** The restaurant. */
    val id: UUID,
    /** Its slug. */
    val slug: String,
    /** Its name. */
    val name: String,
    /** Its cuisines joined into one line, or null when it has none. */
    val cuisineLine: String?,
    /** Its main category tag, or null. */
    val category: String?,
    /** Price level from 1 to 4, or null when not set. */
    val priceLevel: Int?,
    /** The name of the area it is in, or null. */
    val area: String?,
    /** Distance from the point asked about, in meters, or null when no point was given. */
    val distanceM: Int?,
    /** When it closes next, as HH:mm in Lisbon, or null when closed or unknown. */
    val closesAt: String?,
    /** Whether it is open now, or null when its hours are not known. */
    val isOpenNow: Boolean?,
    /** The main photo, or null. */
    val heroPhotoUrl: String?,
    /** The hero photo and then the gallery. */
    val photoUrls: List<String>,
    /** Where it is, or null. */
    val location: Point?,
    /** Why the card fits the person; only decks fill it in, everywhere else it is empty. */
    val matchReasons: List<MatchReason> = emptyList(),
)
