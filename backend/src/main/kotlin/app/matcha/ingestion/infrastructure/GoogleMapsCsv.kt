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
import tools.jackson.dataformat.csv.CsvReadFeature
import java.io.Reader
import java.time.Instant

@Component
class GoogleMapsCsv(
    private val json: JsonMapper,
) : PlaceFormat {
    private val csv = CsvMapper.builder().enable(CsvReadFeature.WRAP_AS_ARRAY).build()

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
                address = Cleaning.address(f["address"]),
                phone = Cleaning.phone(f["phoneUnformatted"], f["phone"]),
                website = Cleaning.website(f["website"]),
                lat = Cleaning.coordinate(lat),
                lng = Cleaning.coordinate(lng),
                countryCode = Cleaning.text(f["countryCode"])?.uppercase(),
                priceLevel = Cleaning.priceLevel(f["price"]),
                rating = Cleaning.rating(f["totalScore"]) ?: Cleaning.rating(f["rating"]),
                reviewCount = Cleaning.count(f["reviewsCount"]),
                hours = hours(f["openingHours"]) ?: hours(f["businessHours"]),
                tagSlugs = Tagging.suggest(categories, f["category"]),
                permanentlyClosed = f["permanentlyClosed"]?.trim()?.lowercase()?.let { it == "true" },
                scrapedAt = Cleaning.text(f["scrapedAt"])?.let { runCatching { Instant.parse(it) }.getOrNull() },
            ),
            record,
        )
    }

    private fun location(f: Map<String, String>): Pair<Double, Double>? {
        val node = f["location"]?.let { runCatching { json.readTree(it) }.getOrNull() }
        val lat = node?.get("lat")?.asDouble() ?: f["latitude"]?.toDoubleOrNull()
        val lng = node?.get("lng")?.asDouble() ?: f["longitude"]?.toDoubleOrNull()
        if (lat == null || lng == null || lat !in -90.0..90.0 || lng !in -180.0..180.0 || (lat == 0.0 && lng == 0.0)) return null
        return lat to lng
    }

    private fun hours(value: String?) =
        array(value)
            .mapNotNull { day ->
                val name = day.get("day")?.asString() ?: return@mapNotNull null
                val hours = day.get("hours") ?: return@mapNotNull null
                name to if (hours.isArray) hours.values().map { it.asString() } else listOf(hours.asString())
            }.takeIf { it.isNotEmpty() }
            ?.let(Cleaning::hours)

    private fun array(value: String?): List<JsonNode> {
        val node = value?.let { runCatching { json.readTree(it) }.getOrNull() } ?: return emptyList()
        return if (node.isArray) node.values().toList() else emptyList()
    }
}
