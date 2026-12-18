package app.matcha.ingestion.domain

import java.time.Instant

data class StoredPlace(
    val place: SourcePlace,
    val scrapedAt: Instant?,
)
