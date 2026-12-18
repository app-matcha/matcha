package app.matcha.catalog.application

import app.matcha.catalog.ImportOutcome
import app.matcha.catalog.ImportedField
import app.matcha.catalog.ImportedPlace
import app.matcha.catalog.RestaurantClosed
import app.matcha.catalog.RestaurantImports
import app.matcha.catalog.RestaurantUpdated
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.PublishRules
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantContentRepository
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.domain.RestaurantRepository
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Slugs
import app.matcha.catalog.domain.TagRepository
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

@Service
@Transactional(propagation = Propagation.MANDATORY)
class ImportService(
    private val restaurants: RestaurantRepository,
    private val content: RestaurantContentRepository,
    private val finder: RestaurantFinder,
    private val tags: TagRepository,
    private val events: ApplicationEventPublisher,
    private val window: ReviewWindow,
) : RestaurantImports {
    override fun apply(
        place: ImportedPlace,
        changed: Set<ImportedField>?,
    ): ImportOutcome {
        val existing = restaurants.lockBySource(source = place.source, externalId = place.externalId)
        if (existing == null && place.isPermanentlyClosed) return ImportOutcome.SkippedClosed
        val outcome = if (existing == null) create(place) else update(existing, place, changed ?: ImportedField.entries.toSet())
        val id =
            when (outcome) {
                is ImportOutcome.Created -> outcome.restaurantId
                is ImportOutcome.Updated -> outcome.restaurantId
                is ImportOutcome.Closed -> outcome.restaurantId
                is ImportOutcome.Unchanged -> outcome.restaurantId
                ImportOutcome.SkippedClosed -> null
            }
        id?.let { restaurants.markVerified(id = it, at = place.seenAt, staleBefore = window.staleBefore()) }
        return outcome
    }

    private fun create(place: ImportedPlace): ImportOutcome {
        val id = UUID.randomUUID()
        restaurants.insert(
            NewRestaurant(
                id = id,
                slug = Slugs.unique(place.name, restaurants::slugTaken),
                name = place.name,
                source = place.source,
                externalId = place.externalId,
            ),
        )
        val restaurant = requireNotNull(restaurants.lock(id))
        apply(restaurant, place, ImportedField.entries.toSet())
        content.addTags(id, tags.tagsBySlug(place.tagSlugs).map { it.id })
        if (place.isTemporarilyClosed) restaurants.setStatus(id, RestaurantStatus.PAUSED, TEMPORARILY_CLOSED_AT_SOURCE)
        restaurants.recordChange(id, place.source, listOf("created"))
        return ImportOutcome.Created(restaurantId = id, isPaused = place.isTemporarilyClosed)
    }

    private fun update(
        restaurant: Restaurant,
        place: ImportedPlace,
        changed: Set<ImportedField>,
    ): ImportOutcome {
        if (restaurant.status == RestaurantStatus.CLOSED) return ImportOutcome.Unchanged(restaurant.id)
        if (place.isPermanentlyClosed) {
            restaurants.setStatus(restaurant.id, RestaurantStatus.CLOSED, CLOSED_AT_SOURCE)
            restaurants.recordChange(restaurant.id, place.source, listOf("status"))
            if (restaurant.isAnnounced) events.publishEvent(RestaurantClosed(restaurant.id, CLOSED_AT_SOURCE))
            return ImportOutcome.Closed(restaurant.id)
        }
        val applied = apply(restaurant, place, changed).toMutableList()
        if (ImportedField.TAGS in changed && addTags(restaurant.id, place.tagSlugs)) applied += ImportedField.TAGS.value
        val status = if (ImportedField.TEMPORARILY_CLOSED in changed) nextStatus(restaurant, place.isTemporarilyClosed) else null
        if (status != null) {
            restaurants.setStatus(restaurant.id, status.first, status.second)
            applied += "status"
        }
        if (applied.isEmpty()) return ImportOutcome.Unchanged(restaurant.id)
        restaurants.recordChange(restaurant.id, place.source, applied)
        if (restaurant.isAnnounced) events.publishEvent(RestaurantUpdated(restaurant.id, applied))
        return ImportOutcome.Updated(
            restaurantId = restaurant.id,
            changed = applied,
            isPaused =
                status?.second == TEMPORARILY_CLOSED_AT_SOURCE,
        )
    }

    private fun nextStatus(
        restaurant: Restaurant,
        isTemporarilyClosed: Boolean,
    ): Pair<RestaurantStatus, String?>? {
        val isPausedBySource = restaurant.status == RestaurantStatus.PAUSED && restaurant.statusReason == TEMPORARILY_CLOSED_AT_SOURCE
        return when {
            isTemporarilyClosed && restaurant.status != RestaurantStatus.PAUSED -> RestaurantStatus.PAUSED to TEMPORARILY_CLOSED_AT_SOURCE
            isTemporarilyClosed || !isPausedBySource -> null
            restaurant.publishedAt == null -> RestaurantStatus.DRAFT to null
            PublishRules.missing(requireNotNull(finder.details(restaurant.id))).isEmpty() -> RestaurantStatus.LIVE to null
            else -> RestaurantStatus.PAUSED to INCOMPLETE
        }
    }

    private fun apply(
        restaurant: Restaurant,
        place: ImportedPlace,
        fields: Set<ImportedField>,
    ): List<String> {
        val location = GeoPoint(lat = place.lat, lng = place.lng)
        var updated = restaurant
        val applied = mutableListOf<String>()
        if (ImportedField.NAME in fields && restaurant.name != place.name) {
            updated = updated.copy(name = place.name)
            applied += ImportedField.NAME.value
        }
        if (ImportedField.LOCATION in fields && restaurant.location != location) {
            updated = updated.copy(location = location)
            applied += ImportedField.LOCATION.value
        }
        if (updated != restaurant) restaurants.save(updated)
        if (ImportedField.LOCATION.value in applied) {
            val area = restaurants.assignArea(restaurant.id)
            if (area != restaurant.areaId) applied += "area"
        }
        return applied
    }

    // NOTE: Adds the scrape's tags that the place lacks. Tags are never removed, so a curator's tags stay.
    private fun addTags(
        id: UUID,
        slugs: List<String>,
    ): Boolean {
        val current = requireNotNull(finder.details(id)).tags.map { it.slug }.toSet()
        val missing = tags.tagsBySlug(slugs).filter { it.slug !in current }
        if (missing.isEmpty()) return false
        content.addTags(id, missing.map { it.id })
        return true
    }

    private companion object {
        const val CLOSED_AT_SOURCE = "closed_at_source"
        const val TEMPORARILY_CLOSED_AT_SOURCE = "temporarily_closed_at_source"
        const val INCOMPLETE = "incomplete"
    }
}
