package app.matcha.ingestion

import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic

/** A source changed what it says about a place the catalog already has. */
@EventType(name = "place.changed", topic = Topic.INGESTION)
data class PlaceChanged(
    override val source: String,
    override val externalId: String,
    /** The fields that changed. */
    val changed: List<String>,
    override val meta: EventMeta = EventMeta(),
) : PlaceEvent
