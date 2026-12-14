package app.matcha.catalog.api

import app.matcha.catalog.application.DishPhoto
import app.matcha.catalog.application.PlaceDetailsImport
import app.matcha.catalog.application.PlaceDetailsRow
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.ApplicationRunner
import org.springframework.boot.SpringApplication
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.context.ApplicationContext
import org.springframework.stereotype.Component
import tools.jackson.databind.json.JsonMapper
import tools.jackson.dataformat.csv.CsvMapper
import java.net.URI
import java.nio.file.Files
import java.nio.file.Path
import kotlin.system.exitProcess

@Component
@ConditionalOnProperty("matcha.catalog.place-details-file")
class PlaceDetailsCommand(
    private val import: PlaceDetailsImport,
    private val json: JsonMapper,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = Path.of(context.environment.getRequiredProperty("matcha.catalog.place-details-file"))
        val source = context.environment.getProperty("matcha.catalog.place-details-source", "google")
        val photos =
            context.environment
                .getProperty("matcha.catalog.place-photos-file")
                ?.let { photos(Path.of(it)) }
                .orEmpty()
        val report = import.run(read(source, file, photos))
        log.info("Place details from {}: {}", file.fileName, report)
        if (context.environment.getProperty("matcha.catalog.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    fun read(
        source: String,
        file: Path,
        photos: Map<String, List<PlacePhoto>> = emptyMap(),
    ): List<PlaceDetailsRow> =
        rows(file)
            .mapNotNull { row ->
                val id =
                    row["placeIdChIJ"]?.takeIf { it.isNotBlank() }
                        ?: row["placeId"]?.takeIf { it.startsWith("ChIJ") }
                        ?: return@mapNotNull null
                val scraped = photos[id.trim()].orEmpty()
                val gallery = scraped.filter { it.kind == "photo" }.map { it.url }
                val booking = booking(row)
                PlaceDetailsRow(
                    source = source,
                    externalId = id.trim(),
                    address = row["address"].text(),
                    phone = row["phone"].text(),
                    price = row["price"].text(),
                    heroPhotoUrl = gallery.firstOrNull() ?: row["imageUrl"].text()?.takeIf { it.startsWith("https://") },
                    photoUrls = gallery.ifEmpty { urls(row["imageUrls"].text()) },
                    hours = days(row["openingHours"].text()),
                    priceRange = row["price"].text()?.takeIf(PRICE_RANGE::matches),
                    menuUrl = row["menu"].text()?.takeIf { it.startsWith("https://") || it.startsWith("http://") },
                    bookingUrl = booking?.first,
                    bookingProvider = booking?.second,
                    menuPhotoUrls = scraped.filter { it.kind == "menu" }.map { it.url },
                    dishes = scraped.filter { it.kind == "dish" && it.name != null }.map { DishPhoto(requireNotNull(it.name), it.url) },
                )
            }

    data class PlacePhoto(
        val kind: String,
        val name: String?,
        val url: String,
    )

    fun photos(file: Path): Map<String, List<PlacePhoto>> =
        rows(file)
            .filter { it["url"].text()?.startsWith("https://") == true }
            .groupBy({ it.getValue("place_id").trim() }) {
                PlacePhoto(it.getValue("kind").trim(), it["name"].text(), it.getValue("url").trim())
            }

    private fun rows(file: Path): List<Map<String, String>> {
        val csv = CsvMapper.builder().build()
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(Files.readString(file).removePrefix(""))
            .readAll()
    }

    private fun booking(row: Map<String, String>): Pair<String, String?>? {
        val links = list(row["tableReservationLinks"].text())
        links
            .mapNotNull { it["url"]?.asString() }
            .firstOrNull { it.startsWith("https://") && runCatching { URI(it).host }.getOrNull()?.endsWith("google.com") == false }
            ?.let { return it to null }
        return list(row["tableReservationProviders"].text())
            .firstNotNullOfOrNull { provider ->
                val url =
                    provider["reserveTableUrl"]?.asString()?.let { runCatching { URI(it) }.getOrNull() } ?: return@firstNotNullOfOrNull null
                val name = provider["name"]?.asString() ?: return@firstNotNullOfOrNull null
                "https://${url.host}${url.rawPath}" to name
            }
    }

    private fun list(text: String?) =
        text
            ?.let { runCatching { json.readTree(it) }.getOrNull() }
            ?.let { node -> (0 until node.size()).map { node.get(it) } }
            .orEmpty()

    private fun urls(text: String?): List<String> =
        text
            ?.let { runCatching { json.readTree(it) }.getOrNull() }
            ?.let { node -> (0 until node.size()).mapNotNull { node.get(it).asString().takeIf { url -> url.startsWith("https://") } } }
            .orEmpty()

    private fun days(text: String?): Map<String, String> =
        text
            ?.let { runCatching { json.readTree(it) }.getOrNull() }
            ?.let { node -> (0 until node.size()).map { node.get(it) } }
            ?.mapNotNull { day -> day["day"]?.asString()?.let { it to (day["hours"]?.asString() ?: "") } }
            ?.toMap()
            .orEmpty()

    private fun String?.text() = this?.trim()?.takeIf { it.isNotEmpty() && it != "[]" }

    private companion object {
        val PRICE_RANGE = Regex("""^€\d+(–\d+|\+)$""")
    }
}
