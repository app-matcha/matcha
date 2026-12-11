package app.matcha.interactions

import java.util.UUID

interface DeckExclusions {
    fun hiddenFromDeck(userId: UUID): Set<UUID>
}
