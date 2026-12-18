package app.matcha.discovery.application

import java.util.UUID

data class DeckView(
    val deckId: UUID,
    val algorithmVersion: String,
    val cards: List<DeckCard>,
)
