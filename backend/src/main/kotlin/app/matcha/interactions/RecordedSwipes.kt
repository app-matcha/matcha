package app.matcha.interactions

import java.util.UUID

/** What a batch of swipes changed: how many named a real restaurant, and the likes that were not recorded before. */
data class RecordedSwipes(
    /** How many swipes named a restaurant that exists. */
    val accepted: Int,
    /** The likes this batch recorded for the first time. */
    val newLikes: List<NewLike>,
) {
    /** A like recorded by this batch, with the deck it was swiped in. */
    data class NewLike(
        /** The liked restaurant. */
        val restaurantId: UUID,
        /** The deck it was liked in, or null when the swipe named none. */
        val deckId: UUID?,
    )
}
