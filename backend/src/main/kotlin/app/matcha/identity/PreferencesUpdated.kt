package app.matcha.identity

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import java.util.UUID

/** A person changed their preferences. */
@EventType(name = "preferences.updated", topic = Topic.IDENTITY)
data class PreferencesUpdated(
    override val userId: UUID,
    /** What they feel like eating. */
    val cravings: List<String>,
    /** The diets they follow. */
    val dietary: List<String>,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : UserEvent
