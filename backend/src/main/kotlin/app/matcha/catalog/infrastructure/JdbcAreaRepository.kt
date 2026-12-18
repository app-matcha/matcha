package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.AreaBoundary
import app.matcha.catalog.domain.AreaRepository
import app.matcha.catalog.domain.AreaSummary
import app.matcha.catalog.domain.City
import app.matcha.catalog.domain.GeoPoint
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Keeps catalog_city and catalog_area. */
@Repository
class JdbcAreaRepository(
    private val jdbc: JdbcClient,
) : AreaRepository {
    override fun upsertCity(city: City) {
        jdbc
            .sql(
                "insert into catalog_city (id, name, country_code, timezone) values (?, ?, ?, ?) " +
                    "on conflict (id) do update set name = excluded.name, country_code = excluded.country_code, timezone = excluded.timezone",
            ).params(city.id, city.name, city.countryCode, city.timezone)
            .update()
    }

    override fun upsertArea(area: AreaBoundary): Boolean =
        jdbc
            .sql(
                """
                insert into catalog_area (id, city_id, name, code, boundary)
                values (:id, :cityId, :name, :code, ST_Multi(ST_SetSRID(ST_GeomFromGeoJSON(:geoJson), 4326)))
                on conflict (id) do update
                    set city_id = excluded.city_id, name = excluded.name, code = excluded.code,
                        boundary = excluded.boundary, updated_at = now()
                    where catalog_area.city_id is distinct from excluded.city_id
                       or catalog_area.name is distinct from excluded.name
                       or catalog_area.code is distinct from excluded.code
                       or ST_AsBinary(catalog_area.boundary) is distinct from ST_AsBinary(excluded.boundary)
                """.trimIndent(),
            ).param("id", area.id)
            .param("cityId", area.cityId)
            .param("name", area.name)
            .param("code", area.code)
            .param("geoJson", area.geoJson)
            .update() > 0

    override fun assignMissingAreas(): Int =
        jdbc
            .sql(
                """
                update catalog_restaurant r
                set area_id = (select a.id from catalog_area a where ST_Covers(a.boundary, r.location::geometry) order by a.id limit 1),
                    updated_at = now()
                where r.area_id is null and r.location is not null
                  and exists (select 1 from catalog_area a where ST_Covers(a.boundary, r.location::geometry))
                """.trimIndent(),
            ).update()

    override fun areas(near: GeoPoint?): List<AreaSummary> =
        jdbc
            .sql(
                """
                select a.id, a.name, c.name as city,
                       (select count(*) from catalog_restaurant r where r.area_id = a.id and r.status = 'live') as place_count,
                       case when cast(:lat as double precision) is null then null
                            else round(ST_Distance(a.boundary::geography,
                                 ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography))::int end as distance_m
                from catalog_area a
                join catalog_city c on c.id = a.city_id
                order by distance_m nulls last, a.name
                """.trimIndent(),
            ).param("lat", near?.lat, Types.DOUBLE)
            .param("lng", near?.lng, Types.DOUBLE)
            .query { rs, _ ->
                AreaSummary(
                    id = rs.getString("id"),
                    name = rs.getString("name"),
                    city = rs.getString("city"),
                    placeCount = rs.getInt("place_count"),
                    distanceM = rs.intOrNull(DISTANCE_M),
                )
            }.list()
}
