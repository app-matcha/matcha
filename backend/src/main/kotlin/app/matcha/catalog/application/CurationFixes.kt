package app.matcha.catalog.application

import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.NotPublishableException
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.catalog.domain.RestaurantStatus
import org.springframework.stereotype.Service
import java.util.UUID

/** One curator fix: fills what a place is missing and, if asked, publishes it. Blank fields are left as they are. */
data class CurationFixRow(
    val restaurant: String,
    val name: String? = null,
    val cuisine: String? = null,
    val priceLevel: Int? = null,
    val publish: Boolean = false,
)

data class CurationFixReport(
    val rows: Int,
    val changed: Int,
    val published: Int,
    val unknownRestaurants: List<String>,
    val failed: Map<String, String>,
)

/** Applies curator fixes from a file, one place at a time, so one bad row never stops the rest. */
@Service
class CurationFixes(
    private val catalog: CatalogRepository,
    private val curation: Curation,
) {
    fun run(rows: List<CurationFixRow>): CurationFixReport {
        var changed = 0
        var published = 0
        val unknown = mutableListOf<String>()
        val failed = linkedMapOf<String, String>()
        rows.forEach { row ->
            val key = row.restaurant.trim()
            val id = resolve(key)
            if (id == null) {
                unknown += key
                return@forEach
            }
            try {
                if (apply(id, row)) changed++
                if (row.publish && publish(id)) published++
            } catch (e: IllegalArgumentException) {
                failed[key] = e.message ?: "invalid"
            } catch (e: NotPublishableException) {
                failed[key] = e.message ?: "not publishable"
            }
        }
        return CurationFixReport(rows.size, changed, published, unknown, failed)
    }

    private fun apply(
        id: UUID,
        row: CurationFixRow,
    ): Boolean {
        val details = requireNotNull(catalog.details(id))
        val restaurant = details.restaurant
        var changed = false
        row.name?.takeIf { it.isNotBlank() && it.trim() != restaurant.name }?.let {
            curation.rename(id, it)
            changed = true
        }
        row.cuisine?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }?.let { cuisine ->
            val slugs = details.tags.map { it.slug }
            if (cuisine !in slugs) {
                curation.setTags(id, slugs + cuisine)
                changed = true
            }
        }
        row.priceLevel?.takeIf { it != restaurant.priceLevel }?.let {
            curation.setInfo(id, RestaurantInfo(restaurant.address, restaurant.phone, restaurant.website, it))
            changed = true
        }
        return changed
    }

    private fun publish(id: UUID): Boolean {
        val status = requireNotNull(catalog.details(id)).restaurant.status
        if (status !in setOf(RestaurantStatus.DRAFT, RestaurantStatus.PAUSED)) return false
        curation.publish(id)
        return true
    }

    /** A restaurant id, a Google place id or a slug. */
    private fun resolve(key: String): UUID? =
        runCatching { UUID.fromString(key) }.getOrNull()?.takeIf(catalog::exists)
            ?: catalog.findBySource("google", key)?.id
            ?: catalog.idBySlug(key)
}
