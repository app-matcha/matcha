package app.matcha.ingestion.domain

import java.time.Instant
import java.util.UUID

data class StoredPlace(
    val place: SourcePlace,
    val scrapedAt: Instant?,
)

interface PlaceRepository {
    fun lockKey(
        source: String,
        externalId: String,
    )

    fun lock(
        source: String,
        externalId: String,
    ): StoredPlace?

    fun insert(
        source: String,
        place: SourcePlace,
        records: List<SourceRecord>,
    )

    fun update(
        source: String,
        place: SourcePlace,
        records: List<SourceRecord>,
        changed: Boolean,
    )

    fun touch(
        source: String,
        externalId: String,
    )

    fun startRun(
        id: UUID,
        source: String,
        input: String,
    )

    fun finishRun(
        id: UUID,
        report: Map<String, Any>,
    )
}
