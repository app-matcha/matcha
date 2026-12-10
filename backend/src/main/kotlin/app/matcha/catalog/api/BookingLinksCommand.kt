package app.matcha.catalog.api

import app.matcha.catalog.application.BookingLinkImport
import app.matcha.catalog.application.BookingLinkRow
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
@ConditionalOnProperty("matcha.catalog.booking-links-file")
class BookingLinksCommand(
    private val import: BookingLinkImport,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = Path.of(context.environment.getRequiredProperty("matcha.catalog.booking-links-file"))
        val report = import.run(read(file))
        log.info("Booking links from {}: {}", file.fileName, report)
        if (context.environment.getProperty("matcha.catalog.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    private fun read(file: Path): List<BookingLinkRow> {
        val csv = CsvMapper.builder().build()
        val text = Files.readString(file).removePrefix("\uFEFF")
        val header =
            text
                .lineSequence()
                .first()
                .split(",")
                .map { it.trim().trim('"') }
        require(header.containsAll(listOf("restaurant", "thefork_url"))) { "The CSV needs restaurant and thefork_url columns" }
        return csv
            .readerForMapOf(String::class.java)
            .with(csv.schemaWithHeader())
            .readValues<Map<String, String>>(text)
            .readAll()
            .mapNotNull { row ->
                val restaurant = row["restaurant"]?.takeIf { it.isNotBlank() } ?: return@mapNotNull null
                BookingLinkRow(restaurant, row["thefork_url"])
            }
    }
}
