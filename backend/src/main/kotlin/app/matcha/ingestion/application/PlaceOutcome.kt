package app.matcha.ingestion.application

import app.matcha.catalog.ImportOutcome
import app.matcha.catalog.ImportedField

/** What importing one place changed. */
internal data class PlaceOutcome(
    val isNew: Boolean,
    val changed: Set<ImportedField>,
    val isInCountry: Boolean,
    val restaurant: ImportOutcome?,
)
