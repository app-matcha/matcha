package app.matcha.catalog.infrastructure

import app.matcha.catalog.domain.DeckEntry
import app.matcha.catalog.domain.DeckQuery
import app.matcha.catalog.domain.DeckRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.LocalHours
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.Types
import java.time.ZoneOffset
import java.util.UUID

/** Finds live places for decks and search with PostGIS. */
@Repository
class JdbcDeckRepository(
    private val jdbc: JdbcClient,
) : DeckRepository {
    override fun deck(query: DeckQuery): List<DeckEntry> =
        jdbc
            .sql(
                DECK_SQL,
            ).param("lat", query.near?.lat, Types.DOUBLE)
            .param("lng", query.near?.lng, Types.DOUBLE)
            .param("areaId", query.areaId, Types.VARCHAR)
            .param("isBeyondArea", query.isBeyondArea)
            .param("radius", query.radiusM, Types.DOUBLE)
            .param(LIMIT, query.limit)
            .param("excluded", arrayLiteral(query.excluded))
            .param("only", query.only?.let(::arrayLiteral), Types.VARCHAR)
            .param("prices", arrayLiteral(query.prices))
            .param("dietary", arrayLiteral(query.dietary))
            .param("openAt", query.openAt?.atOffset(ZoneOffset.UTC), Types.TIMESTAMP_WITH_TIMEZONE)
            .param("lateOn", query.lateOn?.atOffset(ZoneOffset.UTC), Types.TIMESTAMP_WITH_TIMEZONE)
            .param("defaultZone", DEFAULT_ZONE)
            .query { rs, _ ->
                DeckEntry(id = rs.getObject("id", UUID::class.java), distanceM = rs.intOrNull(DISTANCE_M), awayM = rs.intOrNull("away_m"))
            }.list()

    override fun hours(ids: Collection<UUID>): Map<UUID, LocalHours> {
        if (ids.isEmpty()) return emptyMap()
        val rows =
            jdbc
                .sql(
                    """
                    select r.id, c.timezone, h.weekday, h.opens_minute, h.closes_minute
                    from catalog_restaurant r
                    left join catalog_area a on a.id = r.area_id
                    left join catalog_city c on c.id = a.city_id
                    left join catalog_opening_hours h on h.restaurant_id = r.id
                    where r.id = any(cast(:ids as uuid[]))
                    order by r.id, h.weekday, h.opens_minute
                    """.trimIndent(),
                ).param("ids", arrayLiteral(ids))
                .query { rs, _ ->
                    val weekday = rs.getInt("weekday")
                    val interval =
                        if (rs.wasNull()) {
                            null
                        } else {
                            OpeningInterval(
                                weekday = weekday,
                                opensMinute = rs.getInt("opens_minute"),
                                closesMinute = rs.getInt("closes_minute"),
                            )
                        }
                    HoursRow(rs.getObject("id", UUID::class.java), rs.getString("timezone"), interval)
                }.list()
        return rows.groupBy { it.id }.mapValues { (_, group) ->
            LocalHours(OpeningHours(group.mapNotNull { it.interval }), group.first().timezone)
        }
    }

    override fun search(
        text: String,
        near: GeoPoint?,
        limit: Int,
    ): List<DeckEntry> =
        jdbc
            .sql(
                """
                select r.id,
                       case when cast(:lat as double precision) is null then null
                            else round(ST_Distance(r.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography))::int end as distance_m
                from catalog_restaurant r
                where r.status = 'live'
                  and (r.name ilike :pattern
                       or exists (select 1 from catalog_restaurant_tag rt join catalog_tag t on t.id = rt.tag_id
                                  where rt.restaurant_id = r.id and t.kind in ('cuisine', 'category')
                                    and (t.label ilike :pattern or t.slug ilike :pattern)))
                order by distance_m nulls last, r.name
                limit :limit
                """.trimIndent(),
            ).param("lat", near?.lat, Types.DOUBLE)
            .param("lng", near?.lng, Types.DOUBLE)
            .param(PATTERN, containsLikePattern(text))
            .param(LIMIT, limit)
            .query { rs, _ -> DeckEntry(id = rs.getObject("id", UUID::class.java), distanceM = rs.intOrNull(DISTANCE_M), awayM = null) }
            .list()

    private data class HoursRow(
        val id: UUID,
        val timezone: String?,
        val interval: OpeningInterval?,
    )

    private companion object {
        /** Where a place's city is not known yet. */
        const val DEFAULT_ZONE = "Europe/Lisbon"

        /** A place open past 23:00 counts as open late. */
        const val LATE_MINUTE = 23 * 60
        const val MINUTE_OF_OPEN_AT = "(extract(hour from local.open_at)::int * 60 + extract(minute from local.open_at)::int)"
        const val MINUTE_OF_LATE_ON = "(extract(hour from local.late_on)::int * 60 + extract(minute from local.late_on)::int)"

        /** Live places that pass every deck filter, nearest first, then nearest to the asked area, then at random. */
        val DECK_SQL =
            """
            select r.id,
                   case when cast(:lat as double precision) is null then null
                        else round(ST_Distance(r.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography))::int end as distance_m,
                   case when cast(:isBeyondArea as boolean)
                        then (select round(ST_Distance(r.location, a.boundary::geography))::int
                              from catalog_area a where a.id = cast(:areaId as text)) end as away_m
            from catalog_restaurant r
            left join catalog_area la on la.id = r.area_id
            left join catalog_city lc on lc.id = la.city_id
            cross join lateral (
                select cast(:openAt as timestamptz) at time zone coalesce(lc.timezone, :defaultZone) as open_at,
                       cast(:lateOn as timestamptz) at time zone coalesce(lc.timezone, :defaultZone) as late_on
            ) local
            where r.status = 'live'
              and (local.open_at is null or exists (
                   select 1 from catalog_opening_hours h
                   where h.restaurant_id = r.id
                     and ((h.weekday = extract(isodow from local.open_at)::int
                           and h.opens_minute <= $MINUTE_OF_OPEN_AT
                           and ($MINUTE_OF_OPEN_AT < h.closes_minute or h.closes_minute <= h.opens_minute))
                          or (h.weekday = (extract(isodow from local.open_at)::int + 5) % 7 + 1
                              and h.closes_minute <= h.opens_minute
                              and $MINUTE_OF_OPEN_AT < h.closes_minute))))
              and (local.late_on is null or exists (
                   select 1 from catalog_opening_hours h
                   where h.restaurant_id = r.id
                     and ((h.weekday = extract(isodow from local.late_on)::int
                           and (h.closes_minute <= h.opens_minute or h.closes_minute >= $LATE_MINUTE))
                          or (h.weekday = (extract(isodow from local.late_on)::int + 5) % 7 + 1
                              and h.closes_minute <= h.opens_minute
                              and $MINUTE_OF_LATE_ON < h.closes_minute))))
              and (cast(:areaId as text) is null
                   or (cast(:isBeyondArea as boolean) and r.area_id is distinct from cast(:areaId as text))
                   or (not cast(:isBeyondArea as boolean) and r.area_id = cast(:areaId as text)))
              and not (r.id = any(cast(:excluded as uuid[])))
              and (cast(:only as uuid[]) is null or r.id = any(cast(:only as uuid[])))
              and (cardinality(cast(:prices as int[])) = 0 or r.price_level = any(cast(:prices as int[])))
              and (select count(*) from catalog_restaurant_tag rt join catalog_tag t on t.id = rt.tag_id
                   where rt.restaurant_id = r.id and t.kind = 'dietary' and t.slug = any(cast(:dietary as text[])))
                  = cardinality(cast(:dietary as text[]))
              and (cast(:radius as double precision) is null
                   or ST_DWithin(r.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography, :radius))
            order by distance_m nulls last, away_m nulls last, random()
            limit :limit
            """.trimIndent()
    }
}
