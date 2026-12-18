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
        return PlaceDetailsReport(
            rows = rows.size,
            unknown = tally.unknown,
            updated = tally.updated,
            published = tally.published,
            alreadyLive = tally.live,
            failed = tally.failed,
            missing = tally.missing,
        )
    }

    // A place whose data the database, the photo host or a curation rule refuses is logged and counted; the rest still import.
    private fun importRow(
        row: PlaceDetailsRow,
        tally: Tally,
    ) {
        try {
            val copied = copyPhotos(row)
            tx.executeWithoutResult {
                val restaurant = finder.findBySource(source = row.source, externalId = row.externalId)
                if (restaurant == null) tally.unknown++ else apply(restaurant = restaurant, row = row, copied = copied, tally = tally)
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
            hero = row.heroPhotoUrl?.let { copy(key = key, sourceUrl = it) },
            gallery =
                row.photoUrls
                    .filter { it != row.heroPhotoUrl }
                    .mapIndexedNotNull { i, url -> copy(key = "$key-${i + 1}", sourceUrl = url) },
            menu = row.menuPhotoUrls.mapIndexedNotNull { i, url -> copy(key = "$key-menu-${i + 1}", sourceUrl = url) },
            dishes =
                row.dishes.mapIndexedNotNull { i, dish ->
                    copy(
                        key = "$key-dish-${i + 1}",
                        sourceUrl = dish.photoUrl,
                    )?.let { Dish(name = dish.name, priceCents = null, photoUrl = it) }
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
                address = row.address ?: restaurant.address,
                phone = row.phone ?: restaurant.phone,
                website = restaurant.website,
                priceLevel = ScrapedDetails.priceLevel(row.price) ?: restaurant.priceLevel,
            ),
        )
        val hours = ScrapedDetails.hours(row.hours)
        if (hours.isNotEmpty()) curation.setHours(id, hours)
        val isReplacingHero = restaurant.heroPhotoUrl == null || restaurant.heroPhotoUrl.contains("googleusercontent.com")
        copied.hero?.takeIf { isReplacingHero }?.let { curatedPhotos.setHeroPhoto(id, it) }
        if (copied.gallery.isNotEmpty()) curatedPhotos.setPhotos(id, copied.gallery)
        curation.setMenu(id = id, priceRange = row.priceRange ?: restaurant.priceRange, menuUrl = row.menuUrl ?: restaurant.menuUrl)
        if (restaurant.bookingUrl == null && row.bookingUrl != null) {
            curation.setBookingLink(id = id, url = row.bookingUrl, provider = row.bookingProvider)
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
