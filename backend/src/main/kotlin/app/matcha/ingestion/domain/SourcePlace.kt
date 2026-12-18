package app.matcha.ingestion.domain

import app.matcha.catalog.ImportedField
import app.matcha.catalog.ImportedPlace
import java.time.Instant

data class SourcePlace(
    val externalId: String,
    val name: String,
    val lat: Double,
    val lng: Double,
    val countryCode: String?,
    val tagSlugs: List<String>,
    val isPermanentlyClosed: Boolean?,
    val isTemporarilyClosed: Boolean?,
    val scrapedAt: Instant?,
) {
    fun toImported(
        source: String,
        seenAt: Instant,
    ) = ImportedPlace(
        source = source,
        externalId = externalId,
        name = name,
        lat = lat,
        lng = lng,
        tagSlugs = tagSlugs,
        isPermanentlyClosed = isPermanentlyClosed == true,
        isTemporarilyClosed = isTemporarilyClosed == true,
        seenAt = seenAt,
    )
}

/** The fields that differ from [previous]; a closure the source does not state counts as not closed. */
fun SourcePlace.changedSince(previous: SourcePlace): Set<ImportedField> =
    buildSet {
        if (name != previous.name) add(ImportedField.NAME)
        if (lat != previous.lat || lng != previous.lng) add(ImportedField.LOCATION)
        if (tagSlugs.toSet() != previous.tagSlugs.toSet()) add(ImportedField.TAGS)
        if (isPermanentlyClosed.isTrue != previous.isPermanentlyClosed.isTrue) add(ImportedField.PERMANENTLY_CLOSED)
        if (isTemporarilyClosed.isTrue != previous.isTemporarilyClosed.isTrue) add(ImportedField.TEMPORARILY_CLOSED)
    }

private val Boolean?.isTrue: Boolean get() = this == true
