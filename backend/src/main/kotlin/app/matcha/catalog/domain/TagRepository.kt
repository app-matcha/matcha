package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Reads the tags places can carry. */
interface TagRepository {
    fun tags(): List<Tag>

    fun tagsBySlug(slugs: Collection<String>): List<Tag>
}
