package app.matcha.catalog.api

import app.matcha.catalog.application.CatalogProperties
import app.matcha.catalog.application.PlaceDetailsImport
import app.matcha.platform.cli.OneOffCommand
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component
import java.nio.file.Files

/** `--matcha.catalog.place-details-file=<csv>`: fills in places from a scrape and publishes the ones then complete. */
@Component
@ConditionalOnProperty("matcha.catalog.place-details-file")
class PlaceDetailsCommand(
    private val import: PlaceDetailsImport,
    private val csv: PlaceDetailsCsv,
    private val properties: CatalogProperties,
) : OneOffCommand {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = checkNotNull(properties.placeDetailsFile)
        val photos = properties.placePhotosFile?.let { Files.newBufferedReader(it).use(csv::photos) }.orEmpty()
        val details = Files.newBufferedReader(file).use { csv.read(properties.placeDetailsSource, it, photos) }
        details.unreadable.forEach { log.warn("Place details row skipped: {}", it) }
        val report = import.run(details.rows)
        log.info("Place details from {}: {}, {} rows unreadable", file.fileName, report, details.unreadable.size)
    }
}
