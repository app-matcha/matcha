package app.matcha.ingestion

import app.matcha.platform.events.AggregateRef
import app.matcha.platform.events.DomainEvent

/** An event about one place from a source, keyed by source and id on the ingestion topic. */
sealed interface PlaceEvent : DomainEvent {
    /** The source, such as `google`. */
    val source: String

    /** The source's id for the place. */
    val externalId: String

    override fun aggregate() = AggregateRef(type = "place", id = "$source:$externalId")

    override fun messageKey() = "$source:$externalId"
}
