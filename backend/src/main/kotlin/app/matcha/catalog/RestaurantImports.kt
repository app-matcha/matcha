package app.matcha.catalog

/** Applies places from a source to the catalog. */
interface RestaurantImports {
    /** Applies [place], taking only the [changed] fields from it, or every field when [changed] is null. */
    fun apply(
        place: ImportedPlace,
        changed: Set<ImportedField>?,
    ): ImportOutcome
}
