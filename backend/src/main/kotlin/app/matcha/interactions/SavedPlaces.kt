package app.matcha.interactions

import java.util.UUID

interface SavedPlaces {
    /** Saves each place for the user, as saving one place does. Places already saved stay as they are. */
    fun saveAll(
        userId: UUID,
        restaurantIds: Collection<UUID>,
    )
}
