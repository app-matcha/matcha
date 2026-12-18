package app.matcha.ingestion.domain

import java.util.UUID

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
    )

    fun update(
        source: String,
        place: SourcePlace,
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
