package app.matcha.catalog.domain

import java.util.UUID

/** A restaurant about to be added, as a draft: only what identifies it. */
data class NewRestaurant(
    val id: UUID,
    val slug: String,
    val name: String,
    val source: String,
    val externalId: String,
)
