package app.matcha.catalog.application

import app.matcha.catalog.Point
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.RestaurantDetails

/** The admin list's row for this place. */
internal fun RestaurantDetails.adminRow(highlight: Highlight?): AdminRestaurantRow {
    val r = restaurant
    return AdminRestaurantRow(
        id = r.id,
        slug = r.slug,
        name = r.name,
        status = r.status.value,
        area = areaName,
        heroPhotoUrl = r.heroPhotoUrl,
        highlight = highlight?.value,
        source = r.source,
        externalId = r.externalId,
        missing = PublishRules.missing(this),
    )
}

/** Everything the admin page shows and edits for this place. */
internal fun RestaurantDetails.adminView(highlight: Highlight?): AdminRestaurantView {
    val r = restaurant
    return AdminRestaurantView(
        id = r.id,
        slug = r.slug,
        status = r.status.value,
        statusReason = r.statusReason,
        name = r.name,
        address = r.address,
        phone = r.phone,
        website = r.website,
        location = r.location?.let { Point(lat = it.lat, lng = it.lng) },
        areaId = r.areaId,
        areaName = areaName,
        priceLevel = r.priceLevel,
        priceRange = r.priceRange,
        menuUrl = r.menuUrl,
        bookingUrl = r.bookingUrl,
        bookingProvider = r.bookingProvider,
        heroPhotoUrl = r.heroPhotoUrl,
        photos = photoUrls,
        menuPhotos = menuPhotoUrls,
        dishes = dishes.map { AdminDish(it.name, it.priceCents, it.photoUrl) },
        tags = tags.map { it.slug },
        hours = hours.intervals.map { AdminHours(weekday = it.weekday, opensMinute = it.opensMinute, closesMinute = it.closesMinute) },
        highlight = highlight?.value,
        missing = PublishRules.missing(this),
        source = r.source,
        externalId = r.externalId,
        publishedAt = r.publishedAt,
        verifiedAt = r.verifiedAt,
    )
}

/** The text with its ends trimmed, or null when nothing is left. */
internal fun String?.blankToNull(): String? = this?.run { trim().takeIf { it.isNotEmpty() } }
