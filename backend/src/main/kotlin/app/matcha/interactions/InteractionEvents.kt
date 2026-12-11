package app.matcha.interactions

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

sealed interface InteractionEvent : DomainEvent {
    val userId: UUID

    override fun aggregate() = AggregateRef("user", userId.toString())

    override fun messageKey() = userId.toString()

    override fun payloadExcludes() = setOf("user_id")
}

@EventType(name = "swipe.recorded", topic = Topic.INTERACTIONS)
data class SwipeRecorded(
    override val userId: UUID,
    val swipeId: UUID,
    val restaurantId: UUID,
    val action: String,
    val deckId: UUID?,
    val position: Int?,
    val dwellMs: Int?,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent

@EventType(name = "swipe.undone", topic = Topic.INTERACTIONS)
data class SwipeUndone(
    override val userId: UUID,
    val swipeId: UUID,
    val restaurantId: UUID,
    val action: String,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent

@EventType(name = "restaurant.saved", topic = Topic.INTERACTIONS)
data class RestaurantSaved(
    override val userId: UUID,
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent

@EventType(name = "restaurant.unsaved", topic = Topic.INTERACTIONS)
data class RestaurantUnsaved(
    override val userId: UUID,
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent

@EventType(name = "recommendation.rejected", topic = Topic.INTERACTIONS)
data class RecommendationRejected(
    override val userId: UUID,
    val restaurantId: UUID,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
