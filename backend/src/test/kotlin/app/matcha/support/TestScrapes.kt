package app.matcha.support

import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.ImportReport
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import org.springframework.stereotype.Component
import java.io.StringReader

/** Imports scrape rows the way the import command reads a file. */
@Component
class TestScrapes(
    private val import: PlaceImport,
    private val format: PlaceFormat,
) {
    fun import(rows: List<Map<String, String>>): ImportReport =
        import.run(source = "google", input = "test", records = StringReader(ScrapeRows.csv(rows)).use(format::read))
}
