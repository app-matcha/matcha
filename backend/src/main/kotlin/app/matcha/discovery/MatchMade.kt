package app.matcha.discovery

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person liked a restaurant that fits their taste well enough to call it a match. */
@EventType(name = "match.made", topic = Topic.DISCOVERY)
data class MatchMade(
    override val userId: UUID,
    /** The restaurant. */
    val restaurantId: UUID,
    /** The fit from 0 to 100 when they liked it. */
    val tasteFit: Int,
    /** The deck the like came from, or null when the swipe named none. */
    val deckId: UUID?,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DiscoveryEvent
