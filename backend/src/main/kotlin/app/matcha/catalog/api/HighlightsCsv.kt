package app.matcha.catalog.api

import app.matcha.catalog.application.HighlightRow
import app.matcha.platform.csv.CsvRows
import java.io.Reader

/** Reads `highlights.csv`: a `restaurant` (id, Google place id or slug) and a `kind` (hot or new) per row. */
object HighlightsCsv {
    private const val RESTAURANT = "restaurant"
    private const val KIND = "kind"

    fun read(reader: Reader): List<HighlightRow> =
        CsvRows.read(reader, required = listOf(RESTAURANT, KIND)).mapNotNull { row ->
            row[RESTAURANT]?.takeIf { it.isNotBlank() }?.let { HighlightRow(restaurant = it, kind = row[KIND]) }
        }
}
