package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Replaces what a restaurant lists: its hours, tags, photos, menu photos and dishes. */
interface RestaurantContentRepository {
    fun replaceHours(
        id: UUID,
        hours: List<OpeningInterval>,
    )

    fun addTags(
        id: UUID,
        tagIds: Collection<UUID>,
    )

    fun replaceTags(
        id: UUID,
        tagIds: Collection<UUID>,
    )

    fun replacePhotos(
        id: UUID,
        urls: List<String>,
    )

    fun replaceMenuPhotos(
        id: UUID,
        urls: List<String>,
    )

    fun replaceDishes(
        id: UUID,
        dishes: List<Dish>,
    )
}
