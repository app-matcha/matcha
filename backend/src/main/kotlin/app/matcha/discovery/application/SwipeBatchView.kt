package app.matcha.discovery.application

import java.util.UUID

/** The answer to a batch of swipes: how many were accepted and which new likes fit the person's taste well enough to match. */
data class SwipeBatchView(
    val accepted: Int,
    val matches: List<MatchView>,
) {
    /** A liked restaurant that fits the person's taste at least as well as the match threshold. */
    data class MatchView(
        val restaurantId: UUID,
        val tasteFit: Int,
    )
}
