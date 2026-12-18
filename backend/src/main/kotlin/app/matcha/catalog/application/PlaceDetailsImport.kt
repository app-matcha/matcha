package app.matcha.catalog.application

import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.PhotoCopyRepository
import app.matcha.catalog.domain.PhotoStore
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.ScrapedDetails
import app.matcha.platform.errors.ApplicationException
import org.slf4j.LoggerFactory
import org.springframework.dao.DataAccessException
import org.springframework.stereotype.Service
import org.springframework.transaction.support.TransactionTemplate
import org.springframework.web.client.RestClientException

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
    private val finder: RestaurantFinder,
    private val photoCopies: PhotoCopyRepository,
    private val curation: Curation,
    private val curatedPhotos: CuratedPhotos,
    private val tx: TransactionTemplate,
    private val photos: PhotoStore,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    fun run(rows: List<PlaceDetailsRow>): PlaceDetailsReport {
        val tally = Tally()
        for (row in rows) {
            importRow(row, tally)
        }
        return PlaceDetailsReport(rows.size, tally.unknown, tally.updated, tally.published, tally.live, tally.failed, tally.missing)
    }

    /** A place whose data the database, the photo host or a curation rule refuses is logged and counted; the rest still import. */
    private fun importRow(
        row: PlaceDetailsRow,
        tally: Tally,
    ) {
        try {
            val copied = copyPhotos(row)
            tx.executeWithoutResult {
                val restaurant = finder.findBySource(row.source, row.externalId)
                if (restaurant == null) tally.unknown++ else apply(restaurant, row, copied, tally)
            }
        } catch (e: DataAccessException) {
            failed(row, tally, e)
        } catch (e: RestClientException) {
            failed(row, tally, e)
        } catch (e: ApplicationException) {
            failed(row, tally, e)
        }
    }

    private fun failed(
        row: PlaceDetailsRow,
        tally: Tally,
        e: RuntimeException,
    ) {
        log.warn("Place details for {} failed", row.externalId, e)
        tally.failed++
    }

    private fun copyPhotos(row: PlaceDetailsRow): CopiedPhotos {
        val key = "${row.source}/${row.externalId}"
        return CopiedPhotos(
            hero = row.heroPhotoUrl?.let { copy(key, it) },
            gallery =
                row.photoUrls
                    .filter { it != row.heroPhotoUrl }
                    .mapIndexedNotNull { i, url -> copy("$key-${i + 1}", url) },
            menu = row.menuPhotoUrls.mapIndexedNotNull { i, url -> copy("$key-menu-${i + 1}", url) },
            dishes =
                row.dishes.mapIndexedNotNull { i, dish ->
                    copy("$key-dish-${i + 1}", dish.photoUrl)?.let { Dish(dish.name, null, it) }
                },
        )
    }

    private fun apply(
        restaurant: Restaurant,
        row: PlaceDetailsRow,
        copied: CopiedPhotos,
        tally: Tally,
    ) {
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
        val replacesHero = restaurant.heroPhotoUrl == null || restaurant.heroPhotoUrl.contains("googleusercontent.com")
        copied.hero?.takeIf { replacesHero }?.let { curatedPhotos.setHeroPhoto(id, it) }
        if (copied.gallery.isNotEmpty()) curatedPhotos.setPhotos(id, copied.gallery)
        curation.setMenu(id, row.priceRange ?: restaurant.priceRange, row.menuUrl ?: restaurant.menuUrl)
        if (restaurant.bookingUrl == null && row.bookingUrl != null) {
            curation.setBookingLink(id, row.bookingUrl, row.bookingProvider)
        }
        if (copied.menu.isNotEmpty()) curatedPhotos.setMenuPhotos(id, copied.menu)
        if (copied.dishes.isNotEmpty()) curatedPhotos.setDishes(id, copied.dishes)
        tally.updated++
        publishIfReady(restaurant, tally)
    }

    private fun publishIfReady(
        restaurant: Restaurant,
        tally: Tally,
    ) {
        val gaps = PublishRules.missing(requireNotNull(finder.details(restaurant.id)))
        when {
            restaurant.status == RestaurantStatus.LIVE -> {
                tally.live++
            }

            restaurant.status == RestaurantStatus.DRAFT && gaps.isEmpty() -> {
                curation.publish(restaurant.id)
                tally.published++
            }

            restaurant.status == RestaurantStatus.DRAFT -> {
                gaps.forEach { tally.missing.merge(it, 1, Int::plus) }
            }
        }
    }

    private class Tally {
        var unknown = 0
        var updated = 0
        var published = 0
        var live = 0
        var failed = 0
        val missing = mutableMapOf<String, Int>()
    }

    private data class CopiedPhotos(
        val hero: String?,
        val gallery: List<String>,
        val menu: List<String>,
        val dishes: List<Dish>,
    )

    // NOTE: Copies a photo to storage, unless the same source photo was already copied under this key.
    private fun copy(
        key: String,
        sourceUrl: String,
    ): String? =
        photoCopies.storedPhoto(key, sourceUrl)
            ?: photos.copy(key, sourceUrl)?.also { photoCopies.recordPhoto(key, sourceUrl, it) }
}
