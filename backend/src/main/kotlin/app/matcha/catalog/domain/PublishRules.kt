package app.matcha.catalog.domain

object PublishRules {
    fun missing(details: RestaurantDetails): List<String> {
        val restaurant = details.restaurant
        return buildList {
            if (restaurant.heroPhotoUrl.isNullOrBlank()) add("hero_photo")
            if (restaurant.name.isBlank()) add("name")
            if (restaurant.address.isNullOrBlank()) add("address")
            if (restaurant.location == null) add("location")
            if (restaurant.areaId == null) add("area")
            if (details.tags.none { it.kind == TagKind.CUISINE }) add("cuisine_tags")
            if (restaurant.priceLevel == null) add("price_level")
            if (!details.hours.isKnown) add("opening_hours")
        }
    }
}

class NotPublishableException(
    val missing: List<String>,
) : RuntimeException("Missing ${missing.joinToString(", ")}")

class InvalidTransitionException(
    from: RestaurantStatus,
    to: RestaurantStatus,
) : RuntimeException("Cannot move a ${from.value} restaurant to ${to.value}")
