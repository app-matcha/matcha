package app.matcha.catalog

import java.time.Instant
import java.util.UUID

data class ImportedPlace(
    val source: String,
    val externalId: String,
    val name: String,
    val lat: Double,
    val lng: Double,
    val tagSlugs: List<String>,
    val permanentlyClosed: Boolean,
    val temporarilyClosed: Boolean,
    val seenAt: Instant,
)

enum class ImportedField(
    val value: String,
) {
    NAME("name"),
    LOCATION("location"),
    TAGS("tags"),
    PERMANENTLY_CLOSED("permanently_closed"),
    TEMPORARILY_CLOSED("temporarily_closed"),
}

sealed interface ImportOutcome {
    data class Created(
        val restaurantId: UUID,
        val paused: Boolean,
    ) : ImportOutcome

    data class Updated(
        val restaurantId: UUID,
        val changed: List<String>,
        val paused: Boolean,
    ) : ImportOutcome

    data class Closed(
        val restaurantId: UUID,
    ) : ImportOutcome

    data class Unchanged(
        val restaurantId: UUID,
    ) : ImportOutcome

    data object SkippedClosed : ImportOutcome
}

interface RestaurantImports {
    fun apply(
        place: ImportedPlace,
        changed: Set<ImportedField>?,
    ): ImportOutcome
}
