package app.matcha.catalog.api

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
        val report = import.run(read(source, file))
        log.info("Place details from {}: {}", file.fileName, report)
        if (context.environment.getProperty("matcha.catalog.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    fun read(
        source: String,
        file: Path,
    ): List<PlaceDetailsRow> {
        val csv = CsvMapper.builder().build()
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(Files.readString(file).removePrefix("﻿"))
            .readAll()
            .mapNotNull { row ->
                val id =
                    row["placeIdChIJ"]?.takeIf { it.isNotBlank() }
                        ?: row["placeId"]?.takeIf { it.startsWith("ChIJ") }
                        ?: return@mapNotNull null
                PlaceDetailsRow(
                    source = source,
                    externalId = id.trim(),
                    address = row["address"].text(),
                    phone = row["phone"].text(),
                    price = row["price"].text(),
                    heroPhotoUrl = row["imageUrl"].text()?.takeIf { it.startsWith("https://") },
                    photoUrls = urls(row["imageUrls"].text()),
                    hours = days(row["openingHours"].text()),
                )
            }
    }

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
}
