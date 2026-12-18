package app.matcha.interactions

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A swipe was recorded. */
@EventType(name = "swipe.recorded", topic = Topic.INTERACTIONS)
data class SwipeRecorded(
    override val userId: UUID,
    /** The swipe. */
    val swipeId: UUID,
    /** The place swiped on. */
    val restaurantId: UUID,
    /** `like`, `skip` or `save`. */
    val action: String,
    /** The deck it was in, or null. */
    val deckId: UUID?,
    /** Its position in the deck, from 0, or null. */
    val position: Int?,
    /** How long the card was shown before the swipe, in milliseconds, or null. */
    val dwellMs: Int?,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : InteractionEvent
