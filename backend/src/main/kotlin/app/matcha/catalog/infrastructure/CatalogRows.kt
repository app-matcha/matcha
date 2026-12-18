package app.matcha.catalog.infrastructure

import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Tag
import app.matcha.catalog.domain.TagKind
import java.sql.ResultSet
import java.util.UUID

internal const val DISTANCE_M = "distance_m"
internal const val LIMIT = "limit"
internal const val PATTERN = "pattern"
internal const val STATUS = "status"
internal const val SELECT_RESTAURANT =
    "select id, slug, status, name, address, phone, website, " +
        "ST_Y(location::geometry) as lat, ST_X(location::geometry) as lng, area_id, price_level, " +
        "hero_photo_url, booking_url, booking_provider, price_range, menu_url, source, external_id, verified_at, " +
        "status_reason, published_at from catalog_restaurant"

/** A Postgres array literal of [values], to bind as one parameter and cast in SQL. */
internal fun arrayLiteral(values: Collection<Any>): String = values.joinToString(separator = ",", prefix = "{", postfix = "}")

/** A LIKE pattern that matches [text] anywhere, with LIKE's wildcards in [text] escaped. */
internal fun containsLikePattern(text: String) =
    "%" +
        text
            .replace(
                oldValue = "\\",
                newValue = "\\\\",
            ).replace(oldValue = "%", newValue = "\\%")
            .replace(oldValue = "_", newValue = "\\_") +
        "%"

internal fun ResultSet.toTag() =
    Tag(
        id = getObject("id", UUID::class.java),
        kind = TagKind.fromValue(getString("kind")),
        slug = getString("slug"),
        label = getString("label"),
    )

internal fun ResultSet.toRestaurant(): Restaurant {
    val lat = getObject("lat", Double::class.javaObjectType)
    val lng = getObject("lng", Double::class.javaObjectType)
    return Restaurant(
        id = getObject("id", UUID::class.java),
        slug = getString("slug"),
        status = RestaurantStatus.fromValue(getString(STATUS)),
        name = getString("name"),
        address = getString("address"),
        phone = getString("phone"),
        website = getString("website"),
        location = if (lat != null && lng != null) GeoPoint(lat, lng) else null,
        areaId = getString("area_id"),
        priceLevel = getObject("price_level", Int::class.javaObjectType),
        heroPhotoUrl = getString("hero_photo_url"),
        bookingUrl = getString("booking_url"),
        bookingProvider = getString("booking_provider"),
        priceRange = getString("price_range"),
        menuUrl = getString("menu_url"),
        source = getString("source"),
        externalId = getString("external_id"),
        verifiedAt = getTimestamp("verified_at")?.toInstant(),
        statusReason = getString("status_reason"),
        publishedAt = getTimestamp("published_at")?.toInstant(),
    )
}

/** An optional integer column, such as a distance that is null without a point to measure from. */
internal fun ResultSet.intOrNull(column: String): Int? = getObject(column, Int::class.javaObjectType)
