package app.matcha.catalog

import java.time.Instant

/** A place as a source describes it, ready to apply to the catalog. */
data class ImportedPlace(
    /** The source, such as `google`. */
    val source: String,
    /** The source's id for the place. */
    val externalId: String,
    /** The name. */
    val name: String,
    /** Latitude. */
    val lat: Double,
    /** Longitude. */
    val lng: Double,
    /** Catalog tags the source categories map to. */
    val tagSlugs: List<String>,
    /** Whether the source says it has closed for good. */
    val isPermanentlyClosed: Boolean,
    /** Whether the source says it is closed for now. */
    val isTemporarilyClosed: Boolean,
    /** When the source last saw the place. */
    val seenAt: Instant,
)
