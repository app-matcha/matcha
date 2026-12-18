package app.matcha.catalog

import java.util.UUID

/** Reads restaurants with their photos for curators. */
interface RestaurantPhotos {
    /** The curator view of each of [ids] that exists. */
    fun curatorPlaces(ids: Collection<UUID>): Map<UUID, CuratorPlace>
}
