package app.matcha.catalog

import java.util.UUID

/** What importing one place did to the catalog. */
sealed interface ImportOutcome {
    /** A new restaurant was made as a draft. */
    data class Created(
        /** The new restaurant. */
        val restaurantId: UUID,
        /** Whether it starts paused because the source says it is temporarily closed. */
        val isPaused: Boolean,
    ) : ImportOutcome

    /** An existing restaurant took changes from the source. */
    data class Updated(
        /** The changed restaurant. */
        val restaurantId: UUID,
        /** The fields that changed, as [ImportedField] values. */
        val changed: List<String>,
        /** Whether the restaurant is now paused. */
        val isPaused: Boolean,
    ) : ImportOutcome

    /** An existing restaurant was closed because the source says it closed for good. */
    data class Closed(
        /** The closed restaurant. */
        val restaurantId: UUID,
    ) : ImportOutcome

    /** The restaurant already matched the source. */
    data class Unchanged(
        /** The restaurant. */
        val restaurantId: UUID,
    ) : ImportOutcome

    /** A place new to the catalog that has already closed for good, so it was not added. */
    data object SkippedClosed : ImportOutcome
}
