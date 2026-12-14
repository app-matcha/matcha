package app.matcha.interactions

import java.util.UUID

interface DeckExclusions {
    fun hiddenFromDeck(userId: UUID): Set<UUID>

    /** The hidden places a deck may show again once nothing new is left: only ever skipped, last more than a day ago. */
    fun secondLooks(userId: UUID): Set<UUID>
}
