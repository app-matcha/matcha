package app.matcha.ingestion.infrastructure

import app.matcha.ingestion.domain.PlaceRepository
import app.matcha.ingestion.domain.SourcePlace
import app.matcha.ingestion.domain.SourceRecord
import app.matcha.ingestion.domain.StoredPlace
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import tools.jackson.databind.json.JsonMapper
import java.sql.Timestamp
import java.util.UUID

@Repository
class JdbcPlaceRepository(
    private val jdbc: JdbcClient,
    private val json: JsonMapper,
) : PlaceRepository {
    override fun lockKey(
        source: String,
        externalId: String,
    ) {
        jdbc
            .sql("select pg_advisory_xact_lock(hashtextextended(?, 0))")
            .param("ingestion:$source:$externalId")
            .query { _, _ -> }
            .list()
    }

    override fun lock(
        source: String,
        externalId: String,
    ): StoredPlace? =
        jdbc
            .sql("select place, scraped_at from ingestion_place where source = ? and external_id = ? for update")
            .params(source, externalId)
            .query { rs, _ ->
                StoredPlace(json.readValue(rs.getString("place"), SourcePlace::class.java), rs.getTimestamp("scraped_at")?.toInstant())
            }.optional()
            .orElse(null)

    override fun insert(
        source: String,
        place: SourcePlace,
        records: List<SourceRecord>,
    ) {
        jdbc
            .sql(
                "insert into ingestion_place (source, external_id, record, place, scraped_at) " +
                    "values (?, ?, cast(? as jsonb), cast(? as jsonb), ?)",
            ).params(
                listOf(source, place.externalId, records(records), json.writeValueAsString(place), place.scrapedAt?.let(Timestamp::from)),
            ).update()
    }

    override fun update(
        source: String,
        place: SourcePlace,
        records: List<SourceRecord>,
        changed: Boolean,
    ) {
        jdbc
            .sql(
                "update ingestion_place set record = cast(:record as jsonb), place = cast(:place as jsonb), scraped_at = :scrapedAt, " +
                    "last_seen_at = now(), last_changed_at = case when :changed then now() else last_changed_at end " +
                    "where source = :source and external_id = :externalId",
            ).param("record", records(records))
            .param("place", json.writeValueAsString(place))
            .param("scrapedAt", place.scrapedAt?.let(Timestamp::from))
            .param("changed", changed)
            .param("source", source)
            .param("externalId", place.externalId)
            .update()
    }

    override fun touch(
        source: String,
        externalId: String,
    ) {
        jdbc
            .sql("update ingestion_place set last_seen_at = now() where source = ? and external_id = ?")
            .params(source, externalId)
            .update()
    }

    override fun startRun(
        id: UUID,
        source: String,
        input: String,
    ) {
        jdbc.sql("insert into ingestion_run (id, source, input) values (?, ?, ?)").params(id, source, input).update()
    }

    override fun finishRun(
        id: UUID,
        report: Map<String, Any>,
    ) {
        jdbc
            .sql("update ingestion_run set finished_at = now(), report = cast(? as jsonb) where id = ?")
            .params(json.writeValueAsString(report), id)
            .update()
    }

    private fun records(records: List<SourceRecord>) = json.writeValueAsString(records.map { it.fields })
}
