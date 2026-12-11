package app.matcha.discovery

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

sealed interface DiscoveryEvent : DomainEvent {
    val userId: UUID

    override fun aggregate() = AggregateRef("user", userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}

@EventType(name = "deck.served", topic = Topic.DISCOVERY)
data class DeckServed(
    override val userId: UUID,
    val deckId: UUID,
    val areaId: String?,
    val algorithmVersion: String,
    val restaurantIds: List<UUID>,
    val filters: Map<String, Any>,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DiscoveryEvent

@EventType(name = "match.made", topic = Topic.DISCOVERY)
data class MatchMade(
    override val userId: UUID,
    val restaurantId: UUID,
    val tasteFit: Int,
    val deckId: UUID?,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DiscoveryEvent
