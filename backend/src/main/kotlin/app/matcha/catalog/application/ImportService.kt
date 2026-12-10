package app.matcha.catalog.application

import app.matcha.catalog.ImportOutcome
import app.matcha.catalog.ImportedField
import app.matcha.catalog.ImportedPlace
import app.matcha.catalog.RestaurantClosed
import app.matcha.catalog.RestaurantImports
import app.matcha.catalog.RestaurantUpdated
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Slugs
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional
import java.time.Clock
import java.util.UUID

@Service
@Transactional(propagation = Propagation.MANDATORY)
class ImportService(
    private val catalog: CatalogRepository,
    private val events: ApplicationEventPublisher,
    private val properties: CatalogProperties,
    private val clock: Clock,
) : RestaurantImports {
    override fun apply(
        place: ImportedPlace,
        changed: Set<ImportedField>?,
    ): ImportOutcome {
        val existing = catalog.findBySource(place.source, place.externalId)
        val outcome =
            when {
                existing == null && place.permanentlyClosed -> return ImportOutcome.SkippedClosed
                existing == null -> create(place)
                else -> update(existing, place, changed ?: ImportedField.entries.toSet())
            }
        val id =
            when (outcome) {
                is ImportOutcome.Created -> outcome.restaurantId
                is ImportOutcome.Updated -> outcome.restaurantId
                is ImportOutcome.Closed -> outcome.restaurantId
                is ImportOutcome.Unchanged -> outcome.restaurantId
                ImportOutcome.SkippedClosed -> return outcome
            }
        catalog.markVerified(id, place.seenAt, clock.instant().minus(properties.reviewAfter))
        return outcome
    }

    private fun create(place: ImportedPlace): ImportOutcome {
        val id = UUID.randomUUID()
        catalog.insert(NewRestaurant(id, uniqueSlug(place.name), place.name, place.source, place.externalId))
        val restaurant = requireNotNull(catalog.lock(id))
        apply(restaurant, place, ImportedField.entries.toSet())
        catalog.addTags(id, catalog.tagsBySlug(place.tagSlugs).map { it.id })
        catalog.recordChange(id, place.source, listOf("created"))
        return ImportOutcome.Created(id)
    }

    private fun update(
        restaurant: Restaurant,
        place: ImportedPlace,
        changed: Set<ImportedField>,
    ): ImportOutcome {
        if (restaurant.status == RestaurantStatus.CLOSED) return ImportOutcome.Unchanged(restaurant.id)
        if (place.permanentlyClosed) {
            catalog.setStatus(restaurant.id, RestaurantStatus.CLOSED, CLOSED_AT_SOURCE)
            catalog.recordChange(restaurant.id, place.source, listOf("status"))
            if (restaurant.status != RestaurantStatus.DRAFT) events.publishEvent(RestaurantClosed(restaurant.id, CLOSED_AT_SOURCE))
            return ImportOutcome.Closed(restaurant.id)
        }
        val applied = apply(restaurant, place, changed - ImportedField.TAGS - ImportedField.PERMANENTLY_CLOSED)
        if (applied.isEmpty()) return ImportOutcome.Unchanged(restaurant.id)
        catalog.recordChange(restaurant.id, place.source, applied)
        if (restaurant.status in setOf(RestaurantStatus.LIVE, RestaurantStatus.PAUSED)) {
            events.publishEvent(RestaurantUpdated(restaurant.id, applied))
        }
        return ImportOutcome.Updated(restaurant.id, applied)
    }

    private fun apply(
        restaurant: Restaurant,
        place: ImportedPlace,
        fields: Set<ImportedField>,
    ): List<String> {
        val location = GeoPoint(place.lat, place.lng)
        var updated = restaurant
        val applied = mutableListOf<String>()

        fun <T> set(
            field: ImportedField,
            current: T,
            value: T,
            copy: (Restaurant) -> Restaurant,
        ) {
            if (field in fields && current != value) {
                updated = copy(updated)
                applied += field.value
            }
        }
        set(ImportedField.NAME, restaurant.name, place.name) { it.copy(name = place.name) }
        set(ImportedField.ADDRESS, restaurant.address, place.address) { it.copy(address = place.address) }
        set(ImportedField.PHONE, restaurant.phone, place.phone) { it.copy(phone = place.phone) }
        set(ImportedField.WEBSITE, restaurant.website, place.website) { it.copy(website = place.website) }
        set(ImportedField.LOCATION, restaurant.location, location) { it.copy(location = location) }
        set(ImportedField.PRICE_LEVEL, restaurant.priceLevel, place.priceLevel) { it.copy(priceLevel = place.priceLevel) }
        set(ImportedField.RATING, restaurant.rating, place.rating) { it.copy(rating = place.rating) }
        set(ImportedField.REVIEW_COUNT, restaurant.reviewCount, place.reviewCount) { it.copy(reviewCount = place.reviewCount) }
        if (updated != restaurant) catalog.save(updated)
        if (ImportedField.LOCATION.value in applied) {
            val area = catalog.assignArea(restaurant.id)
            if (area != restaurant.areaId) applied += "area"
        }
        if (ImportedField.HOURS in fields && place.hours != null) {
            val hours = place.hours.map { OpeningInterval(it.weekday, it.opensMinute, it.closesMinute) }
            val current =
                catalog
                    .details(restaurant.id)
                    ?.hours
                    ?.intervals
                    .orEmpty()
            if (hours.sortedWith(ORDER) != current.sortedWith(ORDER)) {
                catalog.replaceHours(restaurant.id, hours)
                applied += ImportedField.HOURS.value
            }
        }
        return applied
    }

    private fun uniqueSlug(name: String): String {
        val base = Slugs.of(name)
        return generateSequence(1) { it + 1 }
            .map { if (it == 1) base else "$base-$it" }
            .first { !catalog.slugTaken(it) }
    }

    private companion object {
        const val CLOSED_AT_SOURCE = "closed_at_source"
        val ORDER = compareBy<OpeningInterval>({ it.weekday }, { it.opensMinute })
    }
}
