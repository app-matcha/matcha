package app.matcha.ingestion.api

import app.matcha.ingestion.application.PlaceImport
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.ApplicationRunner
import org.springframework.boot.SpringApplication
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.context.ApplicationContext
import org.springframework.stereotype.Component
import java.nio.file.Path
import kotlin.system.exitProcess

@Component
@ConditionalOnProperty("matcha.ingestion.import-file")
class ImportCommand(
    private val import: PlaceImport,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = Path.of(context.environment.getRequiredProperty("matcha.ingestion.import-file"))
        val source = context.environment.getProperty("matcha.ingestion.source", "google")
        val report = import.runFile(source, file)
        log.info("Import {} from {}: {}", report.runId, file.fileName, report.asMap())
        if (context.environment.getProperty("matcha.ingestion.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }
}
