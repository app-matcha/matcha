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
        var set = 0
        var removed = 0
        var unchanged = 0
        var blank = 0
        val unknown = mutableListOf<String>()
        val invalid = mutableListOf<String>()
        rows.forEach { row ->
            val key = row.restaurant.trim()
            val url = row.url?.trim().orEmpty()
            if (url.isEmpty()) {
                blank++
                return@forEach
            }
            val id = runCatching { UUID.fromString(key) }.getOrNull()?.takeIf(catalog::exists) ?: catalog.idBySlug(key)
            if (id == null) {
                unknown += key
                return@forEach
            }
            val remove = url.equals(REMOVE, ignoreCase = true)
            try {
                when {
                    !curation.setBookingLink(id, url.takeUnless { remove }) -> unchanged++
                    remove -> removed++
                    else -> set++
                }
            } catch (e: IllegalArgumentException) {
                invalid += key
            } catch (e: NotFoundException) {
                unknown += key
            }
        }
        return BookingLinkReport(rows.size, set, removed, unchanged, blank, unknown, invalid)
    }

    companion object {
        const val REMOVE = "remove"
    }
}
