package app.matcha.catalog.api

import app.matcha.catalog.application.BookingLinkImport
import app.matcha.catalog.application.CatalogProperties
import app.matcha.platform.cli.OneOffCommand
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.stereotype.Component
import java.nio.file.Files

/** `--matcha.catalog.booking-links-file=<csv>`: sets or removes the booking links a curator listed. */
@Component
@ConditionalOnProperty("matcha.catalog.booking-links-file")
class BookingLinksCommand(
    private val import: BookingLinkImport,
    private val properties: CatalogProperties,
) : OneOffCommand {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val file = checkNotNull(properties.bookingLinksFile)
        val report = import.run(Files.newBufferedReader(file).use(BookingLinksCsv::read))
        log.info("Booking links from {}: {}", file.fileName, report)
    }
}
