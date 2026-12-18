package app.matcha.catalog

import java.util.UUID

/** A place as a curator sees it, whatever its status, with its photos numbered as lists name them. */
data class CuratorPlace(
    val id: UUID,
    val slug: String,
    val name: String,
    val status: String,
    /** Photo 1 is the hero photo, 2 and up the gallery in order. */
    val photoUrls: List<String>,
)

interface RestaurantPhotos {
    fun curatorPlaces(ids: Collection<UUID>): Map<UUID, CuratorPlace>
}
