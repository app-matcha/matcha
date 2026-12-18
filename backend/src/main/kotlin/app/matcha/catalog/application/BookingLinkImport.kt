package app.matcha.catalog.application

import app.matcha.catalog.RestaurantLookup
import app.matcha.catalog.domain.BookingLinks
import org.springframework.stereotype.Service
import java.util.UUID

@Service
class BookingLinkImport(
    private val lookup: RestaurantLookup,
    private val curation: Curation,
) {
    fun run(rows: List<BookingLinkRow>): BookingLinkReport {
        val results = rows.map { it.restaurant.trim() to apply(it) }

        fun count(result: RowResult) = results.count { it.second == result }

        fun keys(result: RowResult) = results.filter { it.second == result }.map { it.first }

        return BookingLinkReport(
            rows = rows.size,
            set = count(RowResult.SET),
            removed = count(RowResult.REMOVED),
            unchanged = count(RowResult.UNCHANGED),
            skippedBlank = count(RowResult.BLANK),
            unknownRestaurants = keys(RowResult.UNKNOWN),
            invalid = keys(RowResult.INVALID),
        )
    }

    private fun apply(row: BookingLinkRow): RowResult {
        val key = row.restaurant.trim()
        val url = row.url?.trim().orEmpty()
        val id =
            if (url.isEmpty()) {
                null
            } else {
                lookup.byReference(key)
            }
        return when {
            url.isEmpty() -> RowResult.BLANK
            id == null -> RowResult.UNKNOWN
            else -> setLink(id, url)
        }
    }

    private fun setLink(
        id: UUID,
        url: String,
    ): RowResult {
        val isRemoval = url.equals(REMOVE, ignoreCase = true)
        return when {
            !isRemoval && BookingLinks.normalise(url) == null -> RowResult.INVALID
            !curation.setBookingLink(id, url.takeUnless { isRemoval }) -> RowResult.UNCHANGED
            isRemoval -> RowResult.REMOVED
            else -> RowResult.SET
        }
    }

    private enum class RowResult { SET, REMOVED, UNCHANGED, BLANK, UNKNOWN, INVALID }

    companion object {
        const val REMOVE = "remove"
    }
}
