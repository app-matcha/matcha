package app.matcha.ingestion.application

import app.matcha.catalog.ImportOutcome
import app.matcha.catalog.ImportedField
import app.matcha.catalog.PlaceSources
import app.matcha.catalog.RestaurantImports
import app.matcha.ingestion.PlaceChanged
import app.matcha.ingestion.PlaceImported
import app.matcha.ingestion.domain.Merging
import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.ingestion.domain.PlaceRepository
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.SourceRecord
import org.slf4j.LoggerFactory
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.context.ApplicationEventPublisher
import org.springframework.dao.DataAccessException
import org.springframework.stereotype.Service
import org.springframework.transaction.support.TransactionTemplate
import java.nio.file.Files
import java.nio.file.Path
import java.time.Clock
import java.util.UUID

@ConfigurationProperties("matcha.ingestion")
data class IngestionProperties(
    /** Only places in these countries become catalog drafts; the rest stay ingestion records. */
    val countries: Set<String> = setOf("PT"),
    /** A scrape to import, then exit. */
    val importFile: Path? = null,
    /** Where the places in [importFile] come from. */
    val source: String = PlaceSources.GOOGLE,
)

data class ImportReport(
    val runId: UUID,
    val rows: Int,
    val rejected: Map<String, Int>,
    val failed: Int,
    val duplicatesMerged: Int,
    val places: Int,
    val newPlaces: Int,
    val changedPlaces: Int,
    val outsideCountries: Int,
    val restaurantsCreated: Int,
    val restaurantsUpdated: Int,
    val restaurantsPaused: Int,
    val restaurantsClosed: Int,
    val skippedClosed: Int,
) {
    fun asMap(): Map<String, Any> =
        mapOf(
            "rows" to rows,
            "rejected" to rejected,
            "failed" to failed,
            "duplicates_merged" to duplicatesMerged,
            "places" to places,
            "new_places" to newPlaces,
            "changed_places" to changedPlaces,
            "outside_countries" to outsideCountries,
            "restaurants_created" to restaurantsCreated,
            "restaurants_updated" to restaurantsUpdated,
            "restaurants_paused" to restaurantsPaused,
            "restaurants_closed" to restaurantsClosed,
            "skipped_closed" to skippedClosed,
        )
}

@Service
class PlaceImport(
    private val places: PlaceRepository,
    private val format: PlaceFormat,
    private val restaurants: RestaurantImports,
    private val events: ApplicationEventPublisher,
    private val tx: TransactionTemplate,
    private val properties: IngestionProperties,
    private val clock: Clock,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    fun runFile(
        source: String,
        file: Path,
    ): ImportReport = run(source, file.fileName.toString(), Files.newBufferedReader(file).use(format::read))

    fun run(
        source: String,
        input: String,
        records: List<SourceRecord>,
    ): ImportReport {
        val runId = UUID.randomUUID()
        tx.executeWithoutResult { places.startRun(runId, source, input) }
        val parsed = records.map(format::parse)
        val run =
            Run(
                id = runId,
                rows = records.size,
                rejected = parsed.filterIsInstance<Parsed.Rejected>().groupingBy { it.reason }.eachCount(),
                groups = parsed.filterIsInstance<Parsed.Place>().groupBy { it.place.externalId },
            )
        try {
            for (group in run.groups.values) {
                importGroup(source, group, run)
            }
        } finally {
            tx.executeWithoutResult { places.finishRun(runId, run.report().asMap()) }
        }
        return run.report()
    }

    /** A place the database refuses is logged and counted; the rest of the file still imports. */
    private fun importGroup(
        source: String,
        group: List<Parsed.Place>,
        run: Run,
    ) {
        try {
            run.outcomes += tx.execute { importOne(source, group) }
        } catch (e: DataAccessException) {
            run.failed++
            log.warn("Import of {}:{} failed", source, group.first().place.externalId, e)
        }
    }

    private class Run(
        val id: UUID,
        val rows: Int,
        val rejected: Map<String, Int>,
        val groups: Map<String, List<Parsed.Place>>,
    ) {
        val outcomes = mutableListOf<Outcome>()
        var failed = 0

        fun report() =
            ImportReport(
                runId = id,
                rows = rows,
                rejected = rejected,
                failed = failed,
                duplicatesMerged = groups.values.sumOf { it.size - 1 },
                places = groups.size,
                newPlaces = outcomes.count { it.isNew },
                changedPlaces = outcomes.count { it.changed.isNotEmpty() },
                outsideCountries = outcomes.count { !it.inCountry },
                restaurantsCreated = outcomes.count { it.restaurant is ImportOutcome.Created },
                restaurantsUpdated = outcomes.count { it.restaurant is ImportOutcome.Updated },
                restaurantsPaused = outcomes.count { it.restaurant.isPaused() },
                restaurantsClosed = outcomes.count { it.restaurant is ImportOutcome.Closed },
                skippedClosed = outcomes.count { it.restaurant == ImportOutcome.SkippedClosed },
            )
    }

    private data class Outcome(
        val isNew: Boolean,
        val changed: Set<ImportedField>,
        val inCountry: Boolean,
        val restaurant: ImportOutcome?,
    )

    private fun importOne(
        source: String,
        group: List<Parsed.Place>,
    ): Outcome {
        val incoming = Merging.merge(group.map { it.place })
        places.lockKey(source, incoming.externalId)
        val stored = places.lock(source, incoming.externalId)?.place
        if (stored != null && isOlder(incoming, stored)) {
            places.touch(source, incoming.externalId)
            return Outcome(false, emptySet(), inCountry(stored), null)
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
        val inCountry = inCountry(place)
        val outcome = if (inCountry) restaurants.apply(place.toImported(source, place.scrapedAt ?: clock.instant()), changed) else null
        return Outcome(changed == null, changed.orEmpty(), inCountry, outcome)
    }

    private fun isOlder(
        incoming: SourcePlace,
        stored: SourcePlace,
    ): Boolean {
        val storedAt = stored.scrapedAt ?: return false
        val incomingAt = incoming.scrapedAt ?: return true
        return incomingAt < storedAt
    }

    private fun inCountry(place: SourcePlace) = place.countryCode in properties.countries
}

private fun ImportOutcome?.isPaused() =
    when (this) {
        is ImportOutcome.Created -> paused
        is ImportOutcome.Updated -> paused
        else -> false
    }
