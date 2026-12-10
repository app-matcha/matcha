package app.matcha.ingestion.domain

import app.matcha.catalog.ImportedField
import app.matcha.catalog.ImportedHours
import app.matcha.catalog.ImportedPlace
import java.time.Instant

data class SourceHours(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
)

data class SourcePlace(
    val externalId: String,
    val name: String,
    val address: String?,
    val phone: String?,
    val website: String?,
    val lat: Double,
    val lng: Double,
    val countryCode: String?,
    val priceLevel: Int?,
    val rating: Double?,
    val reviewCount: Int?,
    val hours: List<SourceHours>?,
    val tagSlugs: List<String>,
    val permanentlyClosed: Boolean?,
    val scrapedAt: Instant?,
) {
    fun changedSince(previous: SourcePlace): Set<ImportedField> =
        buildSet {
            if (name != previous.name) add(ImportedField.NAME)
            if (address != previous.address) add(ImportedField.ADDRESS)
            if (phone != previous.phone) add(ImportedField.PHONE)
            if (website != previous.website) add(ImportedField.WEBSITE)
            if (lat != previous.lat || lng != previous.lng) add(ImportedField.LOCATION)
            if (priceLevel != previous.priceLevel) add(ImportedField.PRICE_LEVEL)
            if (rating != previous.rating) add(ImportedField.RATING)
            if (reviewCount != previous.reviewCount) add(ImportedField.REVIEW_COUNT)
            if (hours != previous.hours) add(ImportedField.HOURS)
            if (tagSlugs.toSet() != previous.tagSlugs.toSet()) add(ImportedField.TAGS)
            if ((permanentlyClosed == true) != (previous.permanentlyClosed == true)) add(ImportedField.PERMANENTLY_CLOSED)
        }

    fun toImported(
        source: String,
        seenAt: Instant,
    ) = ImportedPlace(
        source = source,
        externalId = externalId,
        name = name,
        address = address,
        phone = phone,
        website = website,
        lat = lat,
        lng = lng,
        priceLevel = priceLevel,
        rating = rating,
        reviewCount = reviewCount,
        hours = hours?.map { ImportedHours(it.weekday, it.opensMinute, it.closesMinute) },
        tagSlugs = tagSlugs,
        permanentlyClosed = permanentlyClosed == true,
        seenAt = seenAt,
    )
}

data class SourceRecord(
    val fields: Map<String, String>,
)

sealed interface Parsed {
    data class Place(
        val place: SourcePlace,
        val record: SourceRecord,
    ) : Parsed

    data class Rejected(
        val reason: String,
    ) : Parsed
}
