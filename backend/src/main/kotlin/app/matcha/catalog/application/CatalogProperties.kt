package app.matcha.catalog.application

import app.matcha.catalog.PlaceSources
import org.springframework.boot.context.properties.ConfigurationProperties
import java.nio.file.Path
import java.time.Duration

private const val DEFAULT_REVIEW_AFTER_DAYS = 30L

@ConfigurationProperties("matcha.catalog")
data class CatalogProperties(
    /** How long a live place may go unconfirmed by a scrape before it is flagged for review. */
    val reviewAfter: Duration = Duration.ofDays(DEFAULT_REVIEW_AFTER_DAYS),
    /** A scrape to take addresses, phones, prices, hours, photos and booking links from, then exit. */
    val placeDetailsFile: Path? = null,
    /** Where the places in [placeDetailsFile] come from. */
    val placeDetailsSource: String = PlaceSources.GOOGLE,
    /** Fresh photo, menu and dish photo links for the places in [placeDetailsFile]. */
    val placePhotosFile: Path? = null,
    /** The whole set of hot and new places, to replace the current marks with, then exit. */
    val highlightsFile: Path? = null,
    /** Booking links curators set, to apply, then exit. */
    val bookingLinksFile: Path? = null,
)
