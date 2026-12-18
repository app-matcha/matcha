package app.matcha.ingestion.infrastructure

import app.matcha.ingestion.domain.Cleaning
import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.SourceRecord
import app.matcha.ingestion.domain.Tagging
import app.matcha.platform.csv.CsvRows
import org.springframework.stereotype.Component
import tools.jackson.core.JacksonException
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.io.Reader
import java.time.Instant

private const val MAX_LATITUDE = 90.0
private const val MAX_LONGITUDE = 180.0

@Component
class GoogleMapsCsv(
    private val json: JsonMapper,
) : PlaceFormat {
    override fun read(reader: Reader): List<SourceRecord> =
        CsvRows.read(reader).map { row -> SourceRecord(row.filterValues { it.isNotBlank() }) }

    override fun parse(record: SourceRecord): Parsed {
        val f = record.fields
        val externalId =
            Cleaning.text(f["placeIdChIJ"]) ?: Cleaning.text(f["placeId"])?.takeIf { it.startsWith("ChIJ") }
                ?: return Parsed.Rejected("no_place_id")
        val name = Cleaning.text(f["title"]) ?: Cleaning.text(f["name"]) ?: return Parsed.Rejected("no_name")
        val location = json(f["location"]) ?: return Parsed.Rejected("invalid_location")
        val (lat, lng) = location(location, f) ?: return Parsed.Rejected("no_location")
        val categories = json(f["categories"])?.takeIf { it.isMissingNode || it.isArray } ?: return Parsed.Rejected("invalid_categories")
        val scrapedAt = Cleaning.text(f["scrapedAt"])
        val seenAt = scrapedAt?.let { runCatching { Instant.parse(it) }.getOrNull() ?: return Parsed.Rejected("invalid_scraped_at") }
        return Parsed.Place(
            SourcePlace(
                externalId = externalId,
                name = name,
                lat = Cleaning.coordinate(lat),
                lng = Cleaning.coordinate(lng),
                countryCode = Cleaning.text(f["countryCode"])?.uppercase(),
                tagSlugs =
                    Tagging.suggest(
                        listOfNotNull(Cleaning.text(f["categoryName"])) + categories.values().map { it.asString() },
                        f["category"],
                    ),
                isPermanentlyClosed = Cleaning.flag(f["permanentlyClosed"]),
                isTemporarilyClosed = Cleaning.flag(f["temporarilyClosed"]),
                scrapedAt = seenAt,
            ),
        )
    }

    private fun location(
        node: JsonNode,
        f: Map<String, String>,
    ): Pair<Double, Double>? {
        val lat = node.get("lat")?.asDouble() ?: f["latitude"]?.toDoubleOrNull()
        val lng = node.get("lng")?.asDouble() ?: f["longitude"]?.toDoubleOrNull()
        return if (lat != null && lng != null && isOnTheMap(lat, lng)) lat to lng else null
    }

    // NOTE: 0,0 is a placeholder for a missing location, not a real place.
    private fun isOnTheMap(
        lat: Double,
        lng: Double,
    ): Boolean {
        val isPlaceholder = lat == 0.0 && lng == 0.0
        return lat in -MAX_LATITUDE..MAX_LATITUDE && lng in -MAX_LONGITUDE..MAX_LONGITUDE && !isPlaceholder
    }

    // The JSON in the value, a missing node when there is no value, or null when the value is not JSON.
    private fun json(value: String?): JsonNode? =
        if (value.isNullOrBlank()) {
            json.missingNode()
        } else {
            try {
                json.readTree(value)
            } catch (ignored: JacksonException) {
                null
            }
        }
}
