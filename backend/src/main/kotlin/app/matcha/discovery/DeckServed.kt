package app.matcha.discovery

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A deck was served to a person. */
@EventType(name = "deck.served", topic = Topic.DISCOVERY)
data class DeckServed(
    override val userId: UUID,
    /** The deck, which swipes on its cards refer to. */
    val deckId: UUID,
    /** The area the deck was for, or null when it was around a point. */
    val areaId: String?,
    /** How the deck was ranked: by taste, or by distance for a person with no taste yet. */
    val algorithmVersion: String,
    /** The cards in the order served. */
    val restaurantIds: List<UUID>,
    /** The filters the deck was asked with, by their API names. */
    val filters: Map<String, Any>,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DiscoveryEvent
