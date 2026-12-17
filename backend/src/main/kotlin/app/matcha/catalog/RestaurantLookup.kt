package app.matcha.catalog

import java.util.UUID

/** Finds a restaurant by how other data refers to it, whatever its status. */
interface RestaurantLookup {
    /** The restaurant imported from [source] with this id there, such as a Google place id. */
    fun bySource(
        source: String,
        externalId: String,
    ): UUID?

    fun bySlug(slug: String): UUID?
}
