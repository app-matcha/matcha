package app.matcha.catalog

import java.util.UUID

/** Measures how well a restaurant fits a person. */
interface RestaurantFits {
    /** The fit of [card] for [userId], or null when their taste is not known yet. */
    fun fit(
        userId: UUID,
        card: RestaurantCard,
    ): CardFit?
}
