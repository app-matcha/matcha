package app.matcha.ingestion.application

import app.matcha.catalog.ImportOutcome
import app.matcha.ingestion.domain.Parsed
import app.matcha.ingestion.domain.PlaceFormat
import app.matcha.ingestion.domain.PlaceRepository
import app.matcha.ingestion.domain.SourceRecord
import org.slf4j.LoggerFactory
import org.springframework.dao.DataAccessException
import org.springframework.stereotype.Service
import org.springframework.transaction.support.TransactionTemplate
import java.nio.file.Files
import java.nio.file.Path
import java.util.UUID

@Service
class PlaceImport(
    private val places: PlaceRepository,
    private val format: PlaceFormat,
    private val upsert: PlaceUpsert,
    private val tx: TransactionTemplate,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    fun runFile(
        source: String,
        file: Path,
    ): ImportReport = run(source = source, input = file.fileName.toString(), records = Files.newBufferedReader(file).use(format::read))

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
            tx.executeWithoutResult { places.finishRun(runId, run.report().toMap()) }
        }
        return run.report()
    }

    // A place the database refuses is logged and counted; the rest of the file still imports.
    private fun importGroup(
        source: String,
        group: List<Parsed.Place>,
        run: Run,
    ) {
        try {
            run.outcomes += tx.execute { upsert.upsert(source, group) }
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
        val outcomes = mutableListOf<PlaceOutcome>()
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
                outsideCountries = outcomes.count { !it.isInCountry },
                restaurantsCreated = outcomes.count { it.restaurant is ImportOutcome.Created },
                restaurantsUpdated = outcomes.count { it.restaurant is ImportOutcome.Updated },
                restaurantsPaused = outcomes.count { it.restaurant.isPaused() },
                restaurantsClosed = outcomes.count { it.restaurant is ImportOutcome.Closed },
                skippedClosed = outcomes.count { it.restaurant == ImportOutcome.SkippedClosed },
            )
    }
}

private fun ImportOutcome?.isPaused() =
    when (this) {
        is ImportOutcome.Created -> isPaused
        is ImportOutcome.Updated -> isPaused
        is ImportOutcome.Closed, is ImportOutcome.Unchanged, ImportOutcome.SkippedClosed, null -> false
    }
