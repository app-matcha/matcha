package app.matcha.catalog.api

import app.matcha.catalog.application.CatalogProperties
import app.matcha.catalog.application.HighlightImport
import app.matcha.platform.cli.OneOffCommand
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component
import java.nio.file.Files

/** `--matcha.catalog.highlights-file=<csv>`: makes the file the whole set of hot and new places. */
@Component
@ConditionalOnProperty("matcha.catalog.highlights-file")
class HighlightsCommand(
    private val import: HighlightImport,
    private val properties: CatalogProperties,
) : OneOffCommand {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = checkNotNull(properties.highlightsFile)
        val report = import.run(Files.newBufferedReader(file).use(HighlightsCsv::read))
        if (report.unknownRestaurants.isEmpty() && report.invalidKinds.isEmpty()) {
            log.info("Hot and new places from {}: {}", file.fileName, report)
        } else {
            log.warn("Hot and new places from {} not changed: {}", file.fileName, report)
        }
    }
}
