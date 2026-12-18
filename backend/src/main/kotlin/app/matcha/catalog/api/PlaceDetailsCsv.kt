package app.matcha.catalog.api

import app.matcha.catalog.application.DishPhoto
import app.matcha.catalog.application.PlaceDetailsRow
import app.matcha.platform.csv.CsvFormatException
import app.matcha.platform.csv.CsvRows
import org.springframework.stereotype.Component
import tools.jackson.core.JacksonException
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper
import java.io.Reader
import java.net.URI

/**
 * Reads a Google Maps scrape for the place details import. A row whose JSON columns are not JSON is left out and
 * reported, never imported with those columns quietly empty.
 */
@Component
class PlaceDetailsCsv(
    private val json: JsonMapper,
) {
    fun read(
        source: String,
        reader: Reader,
        photos: Map<String, List<PlacePhoto>> = emptyMap(),
    ): PlaceDetailsFile {
        val rows = mutableListOf<PlaceDetailsRow>()
        val unreadable = mutableListOf<String>()
        CsvRows.read(reader).forEachIndexed { i, row ->
            val id = placeId(row)
            if (id == null) {
                unreadable += "row ${i + 1}: no Google place id"
            } else {
                try {
                    rows += detailsRow(source = source, id = id, row = row, scraped = photos[id].orEmpty())
                } catch (e: CsvFormatException) {
                    unreadable += "$id: ${e.message.orEmpty()}"
                }
            }
        }
        return PlaceDetailsFile(rows, unreadable)
    }

    /** The photos file, by place id. Fails on a row without an https link, so a bad file is never half read. */
    fun photos(reader: Reader): Map<String, List<PlacePhoto>> =
        CsvRows
            .read(reader, required = listOf(PLACE_ID, KIND, URL))
            .mapIndexed { i, row ->
                val url =
                    row[URL].text()?.takeIf { it.startsWith(HTTPS) } ?: throw CsvFormatException("photo row ${i + 1}: url must be https")
                row.getValue(PLACE_ID).trim() to PlacePhoto(kind = row.getValue(KIND).trim(), name = row["name"].text(), url = url)
            }.groupBy({ it.first }, { it.second })

    private fun placeId(row: Map<String, String>): String? =
        row["placeIdChIJ"].text() ?: row["placeId"].text()?.takeIf { it.startsWith("ChIJ") }

    private fun detailsRow(
        source: String,
        id: String,
        row: Map<String, String>,
        scraped: List<PlacePhoto>,
    ): PlaceDetailsRow {
        val gallery = scraped.filter { it.kind == "photo" }.map { it.url }
        val booking = booking(row)
        return PlaceDetailsRow(
            source = source,
            externalId = id,
            address = row["address"].text(),
            phone = row["phone"].text(),
            price = row["price"].text(),
            heroPhotoUrl = gallery.firstOrNull() ?: row["imageUrl"].text()?.takeIf { it.startsWith(HTTPS) },
            photoUrls = gallery.ifEmpty { array(row, "imageUrls").map { it.asString() }.filter { it.startsWith(HTTPS) } },
            hours =
                array(row, "openingHours")
                    .mapNotNull { day -> day["day"]?.asString()?.let { it to day["hours"]?.asString().orEmpty() } }
                    .toMap(),
            priceRange = row["price"].text()?.takeIf(PRICE_RANGE::matches),
            menuUrl = row["menu"].text()?.takeIf { it.startsWith(HTTPS) || it.startsWith("http://") },
            bookingUrl = booking?.first,
            bookingProvider = booking?.second,
            menuPhotoUrls = scraped.filter { it.kind == "menu" }.map { it.url },
            dishes =
                scraped.filter { it.kind == "dish" }.mapNotNull { photo ->
                    photo.name?.let { DishPhoto(name = it, photoUrl = photo.url) }
                },
        )
    }

    // The table reservation link, else the Google reservation page of the first reservation provider, with its name.
    private fun booking(row: Map<String, String>): Pair<String, String?>? {
        val link =
            array(row, "tableReservationLinks")
                .mapNotNull { it["url"]?.asString() }
                .firstOrNull { it.startsWith(HTTPS) && host(it)?.endsWith("google.com") == false }
        if (link != null) return link to null
        return array(row, "tableReservationProviders").firstNotNullOfOrNull { provider ->
            val url = provider["reserveTableUrl"]?.asString()?.let { runCatching { URI(it) }.getOrNull() }
            val name = provider["name"]?.asString()
            if (url == null || name == null) null else "$HTTPS${url.host}${url.rawPath}" to name
        }
    }

    private fun host(url: String): String? = runCatching { URI(url).host }.getOrNull()

    // The items of the JSON array in the column, none when it is empty; a column that is not a JSON array fails the row.
    private fun array(
        row: Map<String, String>,
        column: String,
    ): List<JsonNode> {
        val text = row[column].text() ?: return emptyList()
        val node =
            try {
                json.readTree(text)
            } catch (e: JacksonException) {
                throw CsvFormatException("$column is not JSON: ${e.originalMessage}", e)
            }
        if (!node.isArray) throw CsvFormatException("$column is not a JSON array")
        return node.values().toList()
    }

    private fun String?.text() = this?.run { trim().takeIf { it.isNotEmpty() && it != "[]" } }

    private companion object {
        const val HTTPS = "https://"
        const val PLACE_ID = "place_id"
        const val KIND = "kind"
        const val URL = "url"
        val PRICE_RANGE = Regex("""^€\d+(–\d+|\+)$""")
    }
}
