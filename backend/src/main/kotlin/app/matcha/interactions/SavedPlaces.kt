package app.matcha.interactions

import java.util.UUID

/** Saves places for a person on behalf of other modules. */
interface SavedPlaces {
    /** Saves each place for the user, as saving one place does. Places already saved stay as they are. */
    fun saveAll(
        userId: UUID,
        restaurantIds: Collection<UUID>,
    )
}
