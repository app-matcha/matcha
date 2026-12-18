package app.matcha.catalog.api

import app.matcha.catalog.application.BookingLinkRow
import app.matcha.platform.csv.CsvRows
import java.io.Reader

/** Reads a booking links file: a `restaurant` (id, Google place id or slug) and a `thefork_url` per row. */
object BookingLinksCsv {
    private const val RESTAURANT = "restaurant"
    private const val URL = "thefork_url"

    fun read(reader: Reader): List<BookingLinkRow> =
        CsvRows.read(reader, required = listOf(RESTAURANT, URL)).mapNotNull { row ->
            row[RESTAURANT]?.takeIf { it.isNotBlank() }?.let { BookingLinkRow(restaurant = it, url = row[URL]) }
        }
}
