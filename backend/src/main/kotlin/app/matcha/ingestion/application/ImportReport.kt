package app.matcha.ingestion.application

import java.util.UUID

data class ImportReport(
    val runId: UUID,
    val rows: Int,
    val rejected: Map<String, Int>,
    val failed: Int,
    val duplicatesMerged: Int,
    val places: Int,
    val newPlaces: Int,
    val changedPlaces: Int,
    val outsideCountries: Int,
    val restaurantsCreated: Int,
    val restaurantsUpdated: Int,
    val restaurantsPaused: Int,
    val restaurantsClosed: Int,
    val skippedClosed: Int,
) {
    fun toMap(): Map<String, Any> =
        mapOf(
            "rows" to rows,
            "rejected" to rejected,
            "failed" to failed,
            "duplicates_merged" to duplicatesMerged,
            "places" to places,
            "new_places" to newPlaces,
            "changed_places" to changedPlaces,
            "outside_countries" to outsideCountries,
            "restaurants_created" to restaurantsCreated,
            "restaurants_updated" to restaurantsUpdated,
            "restaurants_paused" to restaurantsPaused,
            "restaurants_closed" to restaurantsClosed,
            "skipped_closed" to skippedClosed,
        )
}
