package app.matcha.catalog.application

import app.matcha.catalog.domain.CatalogRepository
import app.matcha.platform.web.NotFoundException
import org.springframework.stereotype.Service
import java.util.UUID

data class BookingLinkRow(
    val restaurant: String,
    val url: String?,
)

data class BookingLinkReport(
    val rows: Int,
    val set: Int,
    val removed: Int,
    val unchanged: Int,
    val skippedBlank: Int,
    val unknownRestaurants: List<String>,
    val invalid: List<String>,
)

@Service
class BookingLinkImport(
    private val catalog: CatalogRepository,
    private val curation: Curation,
) {
    fun run(rows: List<BookingLinkRow>): BookingLinkReport {
        val results = rows.map { it.restaurant.trim() to apply(it) }

        fun count(result: RowResult) = results.count { it.second == result }

        fun keys(result: RowResult) = results.filter { it.second == result }.map { it.first }

        return BookingLinkReport(
            rows.size,
            count(RowResult.SET),
            count(RowResult.REMOVED),
            count(RowResult.UNCHANGED),
            count(RowResult.BLANK),
            keys(RowResult.UNKNOWN),
            keys(RowResult.INVALID),
        )
    }

    private fun apply(row: BookingLinkRow): RowResult {
        val key = row.restaurant.trim()
        val url = row.url?.trim().orEmpty()
        val id =
            if (url.isEmpty()) {
                null
            } else {
                runCatching { UUID.fromString(key) }.getOrNull()?.takeIf(catalog::exists)
                    ?: catalog.idBySlug(key)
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
        val remove = url.equals(REMOVE, ignoreCase = true)
        return try {
            when {
                !curation.setBookingLink(id, url.takeUnless { remove }) -> RowResult.UNCHANGED
                remove -> RowResult.REMOVED
                else -> RowResult.SET
            }
        } catch (ignored: IllegalArgumentException) {
            RowResult.INVALID
        } catch (ignored: NotFoundException) {
            RowResult.UNKNOWN
        }
    }

    private enum class RowResult { SET, REMOVED, UNCHANGED, BLANK, UNKNOWN, INVALID }

    companion object {
        const val REMOVE = "remove"
    }
}
