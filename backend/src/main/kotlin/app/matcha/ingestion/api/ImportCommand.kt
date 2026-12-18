package app.matcha.ingestion.api

import app.matcha.ingestion.application.IngestionProperties
import app.matcha.ingestion.application.PlaceImport
import app.matcha.platform.cli.OneOffCommand
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component

/** `--matcha.ingestion.import-file=<csv>`: imports a Google Maps scrape into places and catalog drafts. */
@Component
@ConditionalOnProperty("matcha.ingestion.import-file")
class ImportCommand(
    private val import: PlaceImport,
    private val properties: IngestionProperties,
) : OneOffCommand {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = checkNotNull(properties.importFile)
        val report = import.runFile(properties.source, file)
        log.info("Import {} from {}: {}", report.runId, file.fileName, report.toMap())
    }
}
