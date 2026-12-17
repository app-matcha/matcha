package app.matcha.catalog.application

import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.Highlight
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

data class HighlightRow(
    val restaurant: String,
    val kind: String?,
)

data class HighlightReport(
    val rows: Int,
    val hot: Int,
    val new: Int,
    val unknownRestaurants: List<String>,
    val invalidKinds: List<String>,
)

/**
 * Sets which places are hot or new from a curator's file. The file is the whole set: a place left out of it loses
 * its mark. A file with any unknown restaurant or kind changes nothing, so a typo never clears the deck's lead.
 */
@Service
@Transactional
class HighlightImport(
    private val catalog: CatalogRepository,
) {
    fun run(rows: List<HighlightRow>): HighlightReport {
        val unknown = mutableListOf<String>()
        val invalid = mutableListOf<String>()
        val marks = linkedMapOf<UUID, Highlight>()
        rows.forEach { row ->
            val key = row.restaurant.trim()
            val kind = row.kind?.let(Highlight::of)
            if (kind == null) {
                invalid += key
                return@forEach
            }
            val id = resolve(key)
            if (id == null) {
                unknown += key
                return@forEach
            }
            marks[id] = kind
        }
        if (unknown.isEmpty() && invalid.isEmpty()) catalog.replaceHighlights(marks)
        return HighlightReport(
            rows.size,
            marks.values.count { it == Highlight.HOT },
            marks.values.count { it == Highlight.NEW },
            unknown,
            invalid,
        )
    }

    /** A restaurant id, a Google place id or a slug. */
    private fun resolve(key: String): UUID? =
        runCatching { UUID.fromString(key) }.getOrNull()?.takeIf(catalog::exists)
            ?: catalog.findBySource(GOOGLE, key)?.id
            ?: catalog.idBySlug(key)

    private companion object {
        const val GOOGLE = "google"
    }
}
