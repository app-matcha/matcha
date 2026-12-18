package app.matcha.interactions

import java.util.UUID

/** Tells discovery which places a person should not be dealt again. */
interface DeckExclusions {
    /** The places [userId] recently swiped, saved or rejected. */
    fun hiddenFromDeck(userId: UUID): Set<UUID>

    /** The hidden places a deck may show again once nothing new is left: only ever skipped, last more than a day ago. */
    fun secondLooks(userId: UUID): Set<UUID>
}
