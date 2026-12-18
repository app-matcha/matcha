package app.matcha.catalog.application

import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.PhotoStore
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.ScrapedDetails
import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.support.TransactionTemplate

data class PlaceDetailsRow(
    val source: String,
    val externalId: String,
    val address: String?,
    val phone: String?,
    val price: String?,
    val heroPhotoUrl: String?,
    val photoUrls: List<String> = emptyList(),
    val hours: Map<String, String>,
    val priceRange: String? = null,
    val menuUrl: String? = null,
    val bookingUrl: String? = null,
    val bookingProvider: String? = null,
    val menuPhotoUrls: List<String> = emptyList(),
    val dishes: List<DishPhoto> = emptyList(),
)

data class DishPhoto(
    val name: String,
    val photoUrl: String,
)

data class PlaceDetailsReport(
    val rows: Int,
    val unknown: Int,
    val updated: Int,
    val published: Int,
    val alreadyLive: Int,
    val failed: Int,
    val missing: Map<String, Int>,
)

@Service
class PlaceDetailsImport(
    private val catalog: CatalogRepository,
    private val curation: Curation,
    private val tx: TransactionTemplate,
    private val photos: PhotoStore,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    fun run(rows: List<PlaceDetailsRow>): PlaceDetailsReport {
        var unknown = 0
        var updated = 0
        var published = 0
        var live = 0
        var failed = 0
        val missing = mutableMapOf<String, Int>()
        rows.forEach { row ->
            try {
                val photo = row.heroPhotoUrl?.let { copy("${row.source}/${row.externalId}", it) }
                val gallery =
                    row.photoUrls
                        .filter { it != row.heroPhotoUrl }
                        .mapIndexedNotNull { i, url -> copy("${row.source}/${row.externalId}-${i + 1}", url) }
                val menuPhotos =
                    row.menuPhotoUrls.mapIndexedNotNull { i, url -> copy("${row.source}/${row.externalId}-menu-${i + 1}", url) }
                val dishes =
                    row.dishes.mapIndexedNotNull { i, dish ->
                        copy("${row.source}/${row.externalId}-dish-${i + 1}", dish.photoUrl)?.let { Dish(dish.name, null, it) }
                    }
                tx.executeWithoutResult {
                    val restaurant = catalog.findBySource(row.source, row.externalId)
                    if (restaurant == null) {
                        unknown++
                        return@executeWithoutResult
                    }
                    val id = restaurant.id
                    curation.setInfo(
                        id,
                        RestaurantInfo(
                            row.address ?: restaurant.address,
                            row.phone ?: restaurant.phone,
                            restaurant.website,
                            ScrapedDetails.priceLevel(row.price) ?: restaurant.priceLevel,
                        ),
                    )
                    val hours = ScrapedDetails.hours(row.hours)
                    if (hours.isNotEmpty()) curation.setHours(id, hours)
                    photo
                        ?.takeIf {
                            restaurant.heroPhotoUrl == null || restaurant.heroPhotoUrl.contains("googleusercontent.com")
                        }?.let { curation.setHeroPhoto(id, it) }
                    if (gallery.isNotEmpty()) curation.setPhotos(id, gallery)
                    curation.setMenu(id, row.priceRange ?: restaurant.priceRange, row.menuUrl ?: restaurant.menuUrl)
                    if (restaurant.bookingUrl == null && row.bookingUrl != null) {
                        curation.setBookingLink(id, row.bookingUrl, row.bookingProvider)
                    }
                    if (menuPhotos.isNotEmpty()) curation.setMenuPhotos(id, menuPhotos)
                    if (dishes.isNotEmpty()) curation.setDishes(id, dishes)
                    updated++
                    val gaps = PublishRules.missing(requireNotNull(catalog.details(id)))
                    when {
                        restaurant.status == RestaurantStatus.LIVE -> live++
                        restaurant.status != RestaurantStatus.DRAFT -> Unit
                        gaps.isEmpty() -> {
                            curation.publish(id)
                            published++
                        }
                        else -> gaps.forEach { missing.merge(it, 1, Int::plus) }
                    }
                }
            } catch (e: RuntimeException) {
                log.warn("Place details for {} failed", row.externalId, e)
                failed++
            }
        }
        return PlaceDetailsReport(rows.size, unknown, updated, published, live, failed, missing)
    }

    /** Copies a photo to storage, unless the same source photo was already copied under this key. */
    private fun copy(
        key: String,
        sourceUrl: String,
    ): String? =
        catalog.storedPhoto(key, sourceUrl)
            ?: photos.copy(key, sourceUrl)?.also { catalog.recordPhoto(key, sourceUrl, it) }
}
