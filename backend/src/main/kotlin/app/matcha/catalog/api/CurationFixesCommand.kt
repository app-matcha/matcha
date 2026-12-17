package app.matcha.catalog.api

import app.matcha.catalog.application.CurationFixRow
import app.matcha.catalog.application.CurationFixes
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
@ConditionalOnProperty("matcha.catalog.fixes-file")
class CurationFixesCommand(
    private val fixes: CurationFixes,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = Path.of(context.environment.getRequiredProperty("matcha.catalog.fixes-file"))
        val report = fixes.run(read(file))
        log.info("Curator fixes from {}: {}", file.fileName, report)
        if (context.environment.getProperty("matcha.catalog.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    fun read(file: Path): List<CurationFixRow> {
        val csv = CsvMapper.builder().build()
        val text = Files.readString(file).removePrefix("\uFEFF")
        val header =
            text
                .lineSequence()
                .first()
                .split(",")
                .map { it.trim().trim('"') }
        require("restaurant" in header) { "The CSV needs a restaurant column" }
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(text)
            .readAll()
            .mapNotNull { row ->
                val restaurant = row["restaurant"]?.takeIf { it.isNotBlank() } ?: return@mapNotNull null
                CurationFixRow(
                    restaurant = restaurant,
                    name = row["name"]?.takeIf { it.isNotBlank() },
                    cuisine = row["cuisine"]?.takeIf { it.isNotBlank() },
                    priceLevel = row["price_level"]?.trim()?.takeIf { it.isNotEmpty() }?.toInt(),
                    publish = row["publish"]?.trim()?.lowercase() in setOf("yes", "true", "1"),
                )
            }
    }
}
