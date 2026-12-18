package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

/** Finds live places for decks and search, nearest first. */
interface DeckRepository {
    fun deck(query: DeckQuery): List<DeckEntry>

    fun hours(ids: Collection<UUID>): Map<UUID, LocalHours>

    /** Live places whose name, cuisine or category contains [text], nearest to [near] first, else by name. */
    fun search(
        text: String,
        near: GeoPoint?,
        limit: Int,
    ): List<DeckEntry>
}
