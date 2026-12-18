package app.matcha.catalog.application

import app.matcha.catalog.Point
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.RestaurantDetails
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.TagKind
import java.time.Instant
import java.time.ZoneId
import java.time.ZonedDateTime

/** The zone of a place whose city is not known yet. */
internal const val DEFAULT_ZONE = "Europe/Lisbon"

/** [at] in the place's own time zone. */
internal fun RestaurantDetails.localTime(at: Instant): ZonedDateTime = at.atZone(ZoneId.of(timezone ?: DEFAULT_ZONE))

/** These details if the place is live; a draft, paused or closed place is never shown. */
internal fun RestaurantDetails.ifLive(): RestaurantDetails? = takeIf { it.restaurant.status == RestaurantStatus.LIVE }

/** The card the app shows for this place at [now], [distanceM] away from the point asked for. */
internal fun RestaurantDetails.card(
    distanceM: Int?,
    now: Instant,
): RestaurantCard {
    val closesAt = hours.closesAt(localTime(now))
    return RestaurantCard(
        id = restaurant.id,
        slug = restaurant.slug,
        name = restaurant.name,
        cuisineLine =
            tags
                .filter { it.kind == TagKind.CUISINE }
                .joinToString(" · ") { it.label }
                .ifEmpty { null },
        category = tags.firstOrNull { it.kind == TagKind.CATEGORY }?.label,
        priceLevel = restaurant.priceLevel,
        area = areaName,
        distanceM = distanceM,
        closesAt = closesAt?.let(OpeningHours::closingLabel),
        isOpenNow = if (hours.isKnown) closesAt != null else null,
        heroPhotoUrl = restaurant.heroPhotoUrl,
        photoUrls = photoUrls,
        location = restaurant.location?.let { Point(lat = it.lat, lng = it.lng) },
    )
}
