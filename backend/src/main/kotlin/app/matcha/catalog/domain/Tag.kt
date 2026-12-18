package app.matcha.catalog.domain

import java.util.UUID

data class Tag(
    val id: UUID,
    val kind: TagKind,
    val slug: String,
    val label: String,
)
