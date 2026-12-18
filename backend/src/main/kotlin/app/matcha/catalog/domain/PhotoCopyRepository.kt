package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Remembers which source photo each stored photo was copied from. */
interface PhotoCopyRepository {
    /** The stored copy of the photo saved under [key], if it was copied from [sourceUrl]. */
    fun storedPhoto(
        key: String,
        sourceUrl: String,
    ): String?

    fun recordPhoto(
        key: String,
        sourceUrl: String,
        storedUrl: String,
    )
}
