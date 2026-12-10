package app.matcha.catalog.application

import app.matcha.catalog.domain.CatalogRepository
import org.springframework.stereotype.Service
import java.util.UUID

data class BookingLinkRow(
    val restaurant: String,
    val url: String?,
)

data class BookingLinkReport(
    val rows: Int,
    val set: Int,
    val unchanged: Int,
    val unknownRestaurants: List<String>,
    val invalid: List<String>,
)

@Service
class BookingLinkImport(
    private val catalog: CatalogRepository,
    private val curation: Curation,
) {
    fun run(rows: List<BookingLinkRow>): BookingLinkReport {
        var set = 0
        var unchanged = 0
        val unknown = mutableListOf<String>()
        val invalid = mutableListOf<String>()
        rows.forEach { row ->
            val key = row.restaurant.trim()
            val id = runCatching { UUID.fromString(key) }.getOrNull()?.takeIf { catalog.lock(it) != null } ?: catalog.idBySlug(key)
            if (id == null) {
                unknown += key
                return@forEach
            }
            try {
                if (curation.setBookingLink(id, row.url)) set++ else unchanged++
            } catch (e: IllegalArgumentException) {
                invalid += key
            }
        }
        return BookingLinkReport(rows.size, set, unchanged, unknown, invalid)
    }
}
