package app.matcha.interactions

import java.util.UUID

interface Matches {
    fun matchFit(
        userId: UUID,
        restaurantId: UUID,
    ): Int?

    fun matched(
        userId: UUID,
        restaurantId: UUID,
        deckId: UUID?,
        tasteFit: Int,
    )
}
