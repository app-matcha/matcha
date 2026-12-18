package app.matcha.ingestion.infrastructure

import app.matcha.ingestion.domain.Cleaning
import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.SourceRecord
import app.matcha.ingestion.domain.Tagging
import org.springframework.stereotype.Component
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import tools.jackson.dataformat.csv.CsvMapper
import java.io.Reader
import java.time.Instant

private const val MAX_LATITUDE = 90.0
private const val MAX_LONGITUDE = 180.0

@Component
class GoogleMapsCsv(
    private val json: JsonMapper,
) : PlaceFormat {
    private val csv = CsvMapper.builder().build()

    override fun read(reader: Reader): List<SourceRecord> {
        val text = reader.readText().removePrefix("\uFEFF")
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(text)
            .readAll()
            .map { row -> SourceRecord(row.filterValues { it.isNotBlank() }) }
    }

    override fun parse(record: SourceRecord): Parsed {
        val f = record.fields
        val externalId =
            Cleaning.text(f["placeIdChIJ"]) ?: Cleaning.text(f["placeId"])?.takeIf { it.startsWith("ChIJ") }
                ?: return Parsed.Rejected("no_place_id")
        val name = Cleaning.text(f["title"]) ?: Cleaning.text(f["name"]) ?: return Parsed.Rejected("no_name")
        val (lat, lng) = location(f) ?: return Parsed.Rejected("no_location")
        val categories = listOfNotNull(Cleaning.text(f["categoryName"])) + array(f["categories"]).map { it.asString() }
        return Parsed.Place(
            SourcePlace(
                externalId = externalId,
                name = name,
                lat = Cleaning.coordinate(lat),
                lng = Cleaning.coordinate(lng),
                countryCode = Cleaning.text(f["countryCode"])?.uppercase(),
                tagSlugs = Tagging.suggest(categories, f["category"]),
                permanentlyClosed = Cleaning.flag(f["permanentlyClosed"]),
                temporarilyClosed = Cleaning.flag(f["temporarilyClosed"]),
                scrapedAt = Cleaning.text(f["scrapedAt"])?.let { runCatching { Instant.parse(it) }.getOrNull() },
            ),
        )
    }

    private fun location(f: Map<String, String>): Pair<Double, Double>? {
        val node = f["location"]?.let { runCatching { json.readTree(it) }.getOrNull() }
        val lat = node?.get("lat")?.asDouble() ?: f["latitude"]?.toDoubleOrNull()
        val lng = node?.get("lng")?.asDouble() ?: f["longitude"]?.toDoubleOrNull()
        return if (lat != null && lng != null && isOnTheMap(lat, lng)) lat to lng else null
    }

    // NOTE: 0,0 is a placeholder for a missing location, not a real place.
    private fun isOnTheMap(
        lat: Double,
        lng: Double,
    ): Boolean {
        val placeholder = lat == 0.0 && lng == 0.0
        return lat in -MAX_LATITUDE..MAX_LATITUDE && lng in -MAX_LONGITUDE..MAX_LONGITUDE && !placeholder
    }

    private fun array(value: String?): List<JsonNode> {
        val node = value?.let { runCatching { json.readTree(it) }.getOrNull() } ?: return emptyList()
        return if (node.isArray) node.values().toList() else emptyList()
    }
}
