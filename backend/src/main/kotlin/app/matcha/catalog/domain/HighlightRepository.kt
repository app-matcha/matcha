package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Keeps the curators' hot and new marks. */
interface HighlightRepository {
    /** The hot or new mark of each of [ids] that has one. */
    fun highlights(ids: Collection<UUID>): Map<UUID, Highlight>

    /** Every place a curator marked as [kind]. */
    fun highlighted(kind: Highlight): Set<UUID>

    /** Makes [highlights] the whole set of marked places. */
    fun replaceHighlights(highlights: Map<UUID, Highlight>)

    /** Marks one place as hot or new, or clears its mark when [kind] is null. */
    fun setHighlight(
        id: UUID,
        kind: Highlight?,
    )
}
