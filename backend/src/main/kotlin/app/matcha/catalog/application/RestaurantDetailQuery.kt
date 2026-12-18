package app.matcha.catalog.application

import app.matcha.catalog.RestaurantFits
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.platform.errors.NotFoundException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.util.UUID

/** A live place's page, with how well it fits the user's taste. */
@Service
@Transactional(readOnly = true)
class RestaurantDetailQuery(
    private val finder: RestaurantFinder,
    private val fits: RestaurantFits,
    private val clock: Clock,
) {
    fun restaurant(
        userId: UUID,
        id: UUID,
    ): RestaurantDetailView {
        val details = finder.details(id)?.ifLive() ?: throw NotFoundException("No such restaurant")
        val restaurant = details.restaurant
        val card = details.card(distanceM = null, now = clock.instant())
        val fit = fits.fit(userId, card)
        return RestaurantDetailView(
            id = card.id,
            slug = card.slug,
            name = card.name,
            cuisineLine = card.cuisineLine,
            category = card.category,
            priceLevel = card.priceLevel,
            priceRange = restaurant.priceRange,
            area = card.area,
            closesAt = card.closesAt,
            isOpenNow = card.isOpenNow,
            heroPhotoUrl = card.heroPhotoUrl,
            photoUrls = card.photoUrls,
            location = card.location,
            address = restaurant.address,
            phone = restaurant.phone,
            menuUrl = restaurant.menuUrl,
            menuPhotoUrls = details.menuPhotoUrls,
            dishes = details.dishes.map { DishView(it.name, it.priceCents, it.photoUrl) },
            hours =
                details.hours.intervals.map { interval ->
                    HoursView(
                        weekday = interval.weekday,
                        opens = OpeningInterval.format(interval.opensMinute),
                        closes = OpeningInterval.format(interval.closesMinute),
                    )
                },
            booking = booking(url = restaurant.bookingUrl, provider = restaurant.bookingProvider),
            tasteFit = fit?.tasteFit,
            summaryReason = fit?.run { matchReasons.firstOrNull() },
            matchReasons = fit?.matchReasons.orEmpty(),
        )
    }

    private fun booking(
        url: String?,
        provider: String?,
    ): BookingView? = if (url == null || provider == null) null else BookingView(provider = provider, url = url)
}
