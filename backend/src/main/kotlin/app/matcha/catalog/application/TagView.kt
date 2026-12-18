package app.matcha.catalog.application

import java.util.UUID

data class TagView(
    val id: UUID,
    val kind: String,
    val slug: String,
    val label: String,
)
