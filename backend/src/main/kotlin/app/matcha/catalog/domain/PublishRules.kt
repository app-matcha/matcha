package app.matcha.catalog.domain

object PublishRules {
    private val REQUIRED: List<Pair<String, (RestaurantDetails) -> Boolean>> =
        listOf(
            "hero_photo" to { !it.restaurant.heroPhotoUrl.isNullOrBlank() },
            "name" to { it.restaurant.name.isNotBlank() },
            "address" to { !it.restaurant.address.isNullOrBlank() },
            "location" to { it.restaurant.location != null },
            "area" to { it.restaurant.areaId != null },
            "cuisine_tags" to { details -> details.tags.any { it.kind == TagKind.CUISINE } },
            "price_level" to { it.restaurant.priceLevel != null },
            "opening_hours" to { it.hours.isKnown },
        )

    /** The required fields that [details] lacks, in a fixed order. */
    fun missing(details: RestaurantDetails): List<String> = REQUIRED.filterNot { (_, isPresent) -> isPresent(details) }.map { it.first }
}

class NotPublishableException(
    val missing: List<String>,
) : RuntimeException("Missing ${missing.joinToString(", ")}")

class InvalidTransitionException(
    from: RestaurantStatus,
    to: RestaurantStatus,
) : RuntimeException("Cannot move a ${from.value} restaurant to ${to.value}")
