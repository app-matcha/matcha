package app.matcha.ingestion.application

import app.matcha.catalog.PlaceSources
import org.springframework.boot.context.properties.ConfigurationProperties
import java.nio.file.Path

@ConfigurationProperties("matcha.ingestion")
data class IngestionProperties(
    /** Only places in these countries become catalog drafts; the rest stay ingestion records. */
    val countries: Set<String> = setOf("PT"),
    /** A scrape to import, then exit. */
    val importFile: Path? = null,
    /** Where the places in [importFile] come from. */
    val source: String = PlaceSources.GOOGLE,
)
