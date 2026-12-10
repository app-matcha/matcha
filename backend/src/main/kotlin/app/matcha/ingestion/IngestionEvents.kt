package app.matcha.ingestion

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventMeta
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic

sealed interface PlaceEvent : DomainEvent {
    val source: String
    val externalId: String

    override fun aggregate() = AggregateRef("place", "$source:$externalId")

    override fun messageKey() = "$source:$externalId"
}

@EventType(name = "place.imported", topic = Topic.INGESTION)
data class PlaceImported(
    override val source: String,
    override val externalId: String,
    override val meta: EventMeta = EventMeta(),
) : PlaceEvent

@EventType(name = "place.changed", topic = Topic.INGESTION)
data class PlaceChanged(
    override val source: String,
    override val externalId: String,
    val changed: List<String>,
    override val meta: EventMeta = EventMeta(),
) : PlaceEvent
