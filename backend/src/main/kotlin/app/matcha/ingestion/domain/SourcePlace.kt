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
    val permanentlyClosed: Boolean?,
    val temporarilyClosed: Boolean?,
    val scrapedAt: Instant?,
) {
    fun changedSince(previous: SourcePlace): Set<ImportedField> =
        buildSet {
            if (name != previous.name) add(ImportedField.NAME)
            if (lat != previous.lat || lng != previous.lng) add(ImportedField.LOCATION)
            if (tagSlugs.toSet() != previous.tagSlugs.toSet()) add(ImportedField.TAGS)
            if ((permanentlyClosed == true) != (previous.permanentlyClosed == true)) add(ImportedField.PERMANENTLY_CLOSED)
            if ((temporarilyClosed == true) != (previous.temporarilyClosed == true)) add(ImportedField.TEMPORARILY_CLOSED)
        }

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
        permanentlyClosed = permanentlyClosed == true,
        temporarilyClosed = temporarilyClosed == true,
        seenAt = seenAt,
    )
}

data class SourceRecord(
    val fields: Map<String, String>,
)

sealed interface Parsed {
    data class Place(
        val place: SourcePlace,
    ) : Parsed

    data class Rejected(
        val reason: String,
    ) : Parsed
}
