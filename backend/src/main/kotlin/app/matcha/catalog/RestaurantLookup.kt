package app.matcha.catalog

import java.util.UUID

/** Finds a restaurant by how other data refers to it, whatever its status. */
interface RestaurantLookup {
    /** The restaurant with this Google place id, the id the catalog keeps for places from Google Maps. */
    fun byPlaceId(placeId: String): UUID?

    /** The restaurant a curator's file names by its id, its Google place id or its slug, tried in that order. */
    fun byReference(reference: String): UUID?
}
