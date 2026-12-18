package app.matcha.ingestion

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic

/** A source place was imported for the first time. */
@EventType(name = "place.imported", topic = Topic.INGESTION)
data class PlaceImported(
    override val source: String,
    override val externalId: String,
    override val meta: EventMeta = EventMeta(),
) : PlaceEvent
