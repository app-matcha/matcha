package app.matcha.catalog.application

import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.RestaurantContentRepository
import app.matcha.catalog.domain.RestaurantRepository
import app.matcha.platform.errors.requireValidRequest
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

/** A curator's changes to what a place shows in pictures: its hero photo, gallery, menu photos and dishes. */
@Service
@Transactional
class CuratedPhotos(
    private val restaurants: RestaurantRepository,
    private val content: RestaurantContentRepository,
    private val changes: CuratorChanges,
) {
    fun setHeroPhoto(
        id: UUID,
        url: String,
    ) {
        val restaurant = changes.locked(id)
        requireHttpsUrl(url)
        restaurants.save(restaurant.copy(heroPhotoUrl = url))
        changes.announce(restaurant, listOf("hero_photo"))
    }

    fun setPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        val restaurant = changes.locked(id)
        urls.forEach(::requireHttpsUrl)
        content.replacePhotos(id, urls)
        changes.announce(restaurant, listOf("photos"))
    }

    fun setMenuPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        val restaurant = changes.locked(id)
        urls.forEach(::requireHttpsUrl)
        content.replaceMenuPhotos(id, urls)
        changes.announce(restaurant, listOf("menu_photos"))
    }

    fun setDishes(
        id: UUID,
        dishes: List<Dish>,
    ) {
        val restaurant = changes.locked(id)
        requireValidRequest(dishes.all { it.name.isNotBlank() && (it.priceCents == null || it.priceCents >= 0) }) {
            "Dishes need a name and a price of 0 or more"
        }
        dishes.mapNotNull { it.photoUrl }.forEach(::requireHttpsUrl)
        content.replaceDishes(id, dishes)
        changes.announce(restaurant, listOf("dishes"))
    }
}
