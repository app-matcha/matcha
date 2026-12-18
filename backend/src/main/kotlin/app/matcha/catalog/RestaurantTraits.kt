package app.matcha.catalog

/** What taste is measured on for one restaurant. */
data class RestaurantTraits(
    /** Its cuisine tags. */
    val cuisines: List<String>,
    /** Its category tags. */
    val categories: List<String>,
    /** Its price level, or null. */
    val priceLevel: Int?,
) {
    /** Its cuisine and category tags together. */
    val tags get() = cuisines + categories
}
