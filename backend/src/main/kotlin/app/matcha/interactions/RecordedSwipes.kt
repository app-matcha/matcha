package app.matcha.interactions

import java.util.UUID

/** What a batch of swipes changed: how many named a real restaurant, and the likes that were not recorded before. */
data class RecordedSwipes(
    val accepted: Int,
    val newLikes: List<NewLike>,
) {
    /** A like recorded by this batch, with the deck it was swiped in. */
    data class NewLike(
        val restaurantId: UUID,
        val deckId: UUID?,
    )
}
