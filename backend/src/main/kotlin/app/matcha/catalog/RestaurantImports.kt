package app.matcha.catalog

import java.time.Instant
import java.util.UUID

data class ImportedHours(
    val weekday: Int,
    val opensMinute: Int,
    val closesMinute: Int,
)

data class ImportedPlace(
    val source: String,
    val externalId: String,
    val name: String,
    val address: String?,
    val phone: String?,
    val website: String?,
    val lat: Double,
    val lng: Double,
    val priceLevel: Int?,
    val rating: Double?,
    val reviewCount: Int?,
    val hours: List<ImportedHours>?,
    val tagSlugs: List<String>,
    val permanentlyClosed: Boolean,
    val seenAt: Instant,
)

enum class ImportedField(
    val value: String,
) {
    NAME("name"),
    ADDRESS("address"),
    PHONE("phone"),
    WEBSITE("website"),
    LOCATION("location"),
    PRICE_LEVEL("price_level"),
    RATING("rating"),
    REVIEW_COUNT("review_count"),
    HOURS("hours"),
    TAGS("tags"),
    PERMANENTLY_CLOSED("permanently_closed"),
}

sealed interface ImportOutcome {
    data class Created(
        val restaurantId: UUID,
    ) : ImportOutcome

    data class Updated(
        val restaurantId: UUID,
        val changed: List<String>,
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
