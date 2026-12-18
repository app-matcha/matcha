package app.matcha.catalog.application

import java.util.UUID

data class AdminRestaurantRow(
    val id: UUID,
    val slug: String,
    val name: String,
    val status: String,
    val area: String?,
    val heroPhotoUrl: String?,
    val highlight: String?,
    val source: String?,
    val externalId: String?,
    /** What stops the place from going live, as publish names it. */
    val missing: List<String>,
)
