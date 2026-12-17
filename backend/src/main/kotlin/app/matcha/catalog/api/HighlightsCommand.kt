package app.matcha.catalog.api

import app.matcha.catalog.application.HighlightImport
import app.matcha.catalog.application.HighlightRow
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.ApplicationRunner
import org.springframework.boot.SpringApplication
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.context.ApplicationContext
import org.springframework.stereotype.Component
import tools.jackson.dataformat.csv.CsvMapper
import java.nio.file.Files
import java.nio.file.Path
import kotlin.system.exitProcess

@Component
@ConditionalOnProperty("matcha.catalog.highlights-file")
class HighlightsCommand(
    private val import: HighlightImport,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = Path.of(context.environment.getRequiredProperty("matcha.catalog.highlights-file"))
        val report = import.run(read(file))
        if (report.unknownRestaurants.isEmpty() && report.invalidKinds.isEmpty()) {
            log.info("Hot and new places from {}: {}", file.fileName, report)
        } else {
            log.warn("Hot and new places from {} not changed: {}", file.fileName, report)
        }
        if (context.environment.getProperty("matcha.catalog.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    fun read(file: Path): List<HighlightRow> {
        val csv = CsvMapper.builder().build()
        val text = Files.readString(file).removePrefix("\uFEFF")
        val header =
            text
                .lineSequence()
                .first()
                .split(",")
                .map { it.trim().trim('"') }
        require(header.containsAll(listOf("restaurant", "kind"))) { "The CSV needs restaurant and kind columns" }
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(text)
            .readAll()
            .mapNotNull { row ->
                val restaurant = row["restaurant"]?.takeIf { it.isNotBlank() } ?: return@mapNotNull null
                HighlightRow(restaurant, row["kind"])
            }
    }
}
