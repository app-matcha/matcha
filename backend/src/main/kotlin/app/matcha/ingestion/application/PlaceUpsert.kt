package app.matcha.ingestion.application

import app.matcha.catalog.RestaurantImports
import app.matcha.ingestion.PlaceChanged
import app.matcha.ingestion.PlaceImported
import app.matcha.ingestion.domain.Merging
import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.PlaceRepository
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.changedSince
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Component
import java.time.Clock

/** Keeps the newest version of a scraped place and turns the ones in our countries into restaurants. */
@Component
class PlaceUpsert(
    private val places: PlaceRepository,
    private val restaurants: RestaurantImports,
    private val events: ApplicationEventPublisher,
    private val properties: IngestionProperties,
    private val clock: Clock,
) {
    /** Stores the merged rows of one place and passes it to the catalog, in the caller's transaction. */
    internal fun upsert(
        source: String,
        group: List<Parsed.Place>,
    ): PlaceOutcome {
        val incoming = Merging.merge(group.map { it.place })
        places.lockKey(source, incoming.externalId)
        val stored = places.lock(source, incoming.externalId)?.place
        if (stored != null && isOlder(incoming, stored)) {
            places.touch(source, incoming.externalId)
            return PlaceOutcome(isNew = false, changed = emptySet(), isInCountry = isInCountry(stored), restaurant = null)
        }
        val place = if (stored == null) incoming else Merging.merge(listOf(incoming, stored)).copy(tagSlugs = incoming.tagSlugs)
        // NOTE: null for a new place, which has every field.
        val changed = stored?.let { place.changedSince(it) }
        if (changed == null) {
            places.insert(source, place)
            events.publishEvent(PlaceImported(source, place.externalId))
        } else {
            places.update(source, place, changed.isNotEmpty())
            if (changed.isNotEmpty()) events.publishEvent(PlaceChanged(source, place.externalId, changed.map { it.value }.sorted()))
        }
        val isInCountry = isInCountry(place)
        val outcome = if (isInCountry) restaurants.apply(place.toImported(source, place.scrapedAt ?: clock.instant()), changed) else null
        return PlaceOutcome(isNew = changed == null, changed = changed.orEmpty(), isInCountry = isInCountry, restaurant = outcome)
    }

    private fun isOlder(
        incoming: SourcePlace,
        stored: SourcePlace,
    ): Boolean {
        val storedAt = stored.scrapedAt ?: return false
        val incomingAt = incoming.scrapedAt ?: return true
        return incomingAt < storedAt
    }

    private fun isInCountry(place: SourcePlace) = place.countryCode in properties.countries
}
