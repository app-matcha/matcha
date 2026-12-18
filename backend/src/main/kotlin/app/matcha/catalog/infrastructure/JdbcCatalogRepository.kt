package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.AreaBoundary
import app.matcha.catalog.domain.AreaSummary
import app.matcha.catalog.domain.CatalogRepository
import app.matcha.catalog.domain.City
import app.matcha.catalog.domain.DeckEntry
import app.matcha.catalog.domain.DeckQuery
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.LocalHours
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantDetails
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Tag
import app.matcha.catalog.domain.TagKind
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.time.Instant
import java.util.UUID

@Repository
class JdbcCatalogRepository(
    private val jdbc: JdbcClient,
) : CatalogRepository {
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
            ).param("lat", near?.lat, java.sql.Types.DOUBLE)
            .param("lng", near?.lng, java.sql.Types.DOUBLE)
            .query { rs, _ ->
                AreaSummary(
                    id = rs.getString("id"),
                    name = rs.getString("name"),
                    city = rs.getString("city"),
                    placeCount = rs.getInt("place_count"),
                    distanceM = rs.getObject(DISTANCE_M) as Int?,
                )
            }.list()

    override fun deck(query: DeckQuery): List<DeckEntry> =
        jdbc
            .sql(
                """
                select r.id,
                       case when cast(:lat as double precision) is null then null
                            else round(ST_Distance(r.location, ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography))::int end as distance_m,
                       case when cast(:beyondArea as boolean)
                            then (select round(ST_Distance(r.location, a.boundary::geography))::int
                                  from catalog_area a where a.id = cast(:areaId as text)) end as away_m
                from catalog_restaurant r
                where r.status = 'live'
                  and (cast(:areaId as text) is null
                       or (cast(:beyondArea as boolean) and r.area_id is distinct from cast(:areaId as text))
                       or (not cast(:beyondArea as boolean) and r.area_id = cast(:areaId as text)))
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
                """.trimIndent(),
            ).param("lat", query.near?.lat, java.sql.Types.DOUBLE)
            .param("lng", query.near?.lng, java.sql.Types.DOUBLE)
            .param("areaId", query.areaId, java.sql.Types.VARCHAR)
            .param("beyondArea", query.beyondArea)
            .param("radius", query.radiusM, java.sql.Types.DOUBLE)
            .param(LIMIT, query.limit)
            .param("excluded", query.excluded.joinToString(",", "{", "}"))
            .param("only", query.only?.joinToString(",", "{", "}"), java.sql.Types.VARCHAR)
            .param("prices", query.prices.joinToString(",", "{", "}"))
            .param("dietary", query.dietary.joinToString(",", "{", "}"))
            .query { rs, _ ->
                DeckEntry(rs.getObject("id", UUID::class.java), rs.getObject(DISTANCE_M) as Int?, rs.getObject("away_m") as Int?)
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
                ).param("ids", ids.joinToString(",", "{", "}"))
                .query { rs, _ ->
                    val weekday = rs.getInt("weekday")
                    val interval =
                        if (rs.wasNull()) null else OpeningInterval(weekday, rs.getInt("opens_minute"), rs.getInt("closes_minute"))
                    HoursRow(rs.getObject("id", UUID::class.java), rs.getString("timezone"), interval)
                }.list()
        return rows.groupBy { it.id }.mapValues { (_, group) ->
            LocalHours(OpeningHours(group.mapNotNull { it.interval }), group.first().timezone)
        }
    }

    override fun tags(): List<Tag> =
        jdbc
            .sql("select id, kind, slug, label from catalog_tag order by kind, label")
            .query { rs, _ -> rs.toTag() }
            .list()

    override fun tagsBySlug(slugs: Collection<String>): List<Tag> {
        if (slugs.isEmpty()) return emptyList()
        return jdbc
            .sql("select id, kind, slug, label from catalog_tag where slug in (:slugs) order by kind, label")
            .param("slugs", slugs)
            .query { rs, _ -> rs.toTag() }
            .list()
    }

    override fun findBySource(
        source: String,
        externalId: String,
    ): Restaurant? =
        jdbc
            .sql("$SELECT_RESTAURANT where source = ? and external_id = ? for update")
            .params(source, externalId)
            .query { rs, _ -> rs.toRestaurant() }
            .optional()
            .orElse(null)

    override fun lock(id: UUID): Restaurant? =
        jdbc
            .sql("$SELECT_RESTAURANT where id = ? for update")
            .param(id)
            .query { rs, _ -> rs.toRestaurant() }
            .optional()
            .orElse(null)

    override fun idBySlug(slug: String): UUID? =
        jdbc
            .sql("select id from catalog_restaurant where slug = ?")
            .param(slug)
            .query(UUID::class.java)
            .optional()
            .orElse(null)

    override fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits> {
        if (ids.isEmpty()) return emptyMap()
        val rows =
            jdbc
                .sql(
                    """
                    select r.id, r.price_level, t.kind, t.slug
                    from catalog_restaurant r
                    left join catalog_restaurant_tag rt on rt.restaurant_id = r.id
                    left join catalog_tag t on t.id = rt.tag_id and t.kind in ('cuisine', 'category')
                    where r.id = any(cast(:ids as uuid[]))
                    order by r.id, t.label
                    """.trimIndent(),
                ).param("ids", ids.joinToString(",", "{", "}"))
                .query { rs, _ ->
                    TraitRow(
                        rs.getObject("id", UUID::class.java),
                        rs.getObject("price_level") as Int?,
                        rs.getString("kind"),
                        rs.getString("slug"),
                    )
                }.list()
        return rows.groupBy { it.id }.mapValues { (_, group) ->
            RestaurantTraits(
                cuisines = group.filter { it.kind == "cuisine" }.mapNotNull { it.slug },
                categories = group.filter { it.kind == "category" }.mapNotNull { it.slug },
                priceLevel = group.first().priceLevel,
            )
        }
    }

    override fun highlights(ids: Collection<UUID>): Map<UUID, Highlight> {
        if (ids.isEmpty()) return emptyMap()
        return jdbc
            .sql("select restaurant_id, kind from catalog_highlight where restaurant_id = any(cast(:ids as uuid[]))")
            .param("ids", ids.joinToString(",", "{", "}"))
            .query { rs, _ -> rs.getObject("restaurant_id", UUID::class.java) to Highlight.fromValue(rs.getString("kind")) }
            .list()
            .mapNotNull { (id, kind) -> kind?.let { id to it } }
            .toMap()
    }

    override fun highlighted(kind: Highlight): Set<UUID> =
        jdbc
            .sql("select restaurant_id from catalog_highlight where kind = :kind")
            .param("kind", kind.value)
            .query { rs, _ -> rs.getObject("restaurant_id", UUID::class.java) }
            .set()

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
            ).param("lat", near?.lat, java.sql.Types.DOUBLE)
            .param("lng", near?.lng, java.sql.Types.DOUBLE)
            .param(PATTERN, likePattern(text))
            .param(LIMIT, limit)
            .query { rs, _ -> DeckEntry(rs.getObject("id", UUID::class.java), rs.getObject(DISTANCE_M) as Int?, null) }
            .list()

    override fun replaceHighlights(highlights: Map<UUID, Highlight>) {
        jdbc.sql("delete from catalog_highlight").update()
        highlights.forEach { (id, kind) ->
            jdbc
                .sql("insert into catalog_highlight (restaurant_id, kind) values (?, ?)")
                .params(id, kind.value)
                .update()
        }
    }

    override fun browse(
        text: String?,
        status: RestaurantStatus?,
        limit: Int,
        offset: Int,
    ): Pair<Int, List<UUID>> {
        val where =
            """
            where (cast(:status as text) is null or r.status = cast(:status as text))
              and (cast(:pattern as text) is null or r.name ilike cast(:pattern as text) or r.slug ilike cast(:pattern as text))
            """.trimIndent()
        val pattern =
            text
                ?.trim()
                ?.takeIf { it.isNotEmpty() }
                ?.let(::likePattern)
        val total =
            jdbc
                .sql("select count(*) from catalog_restaurant r $where")
                .param(STATUS, status?.value, java.sql.Types.VARCHAR)
                .param(PATTERN, pattern, java.sql.Types.VARCHAR)
                .query(Int::class.java)
                .single()
        val ids =
            jdbc
                .sql("select r.id from catalog_restaurant r $where order by r.updated_at desc, r.name limit :limit offset :offset")
                .param(STATUS, status?.value, java.sql.Types.VARCHAR)
                .param(PATTERN, pattern, java.sql.Types.VARCHAR)
                .param(LIMIT, limit)
                .param("offset", offset)
                .query { rs, _ -> rs.getObject("id", UUID::class.java) }
                .list()
        return total to ids
    }

    override fun setHighlight(
        id: UUID,
        kind: Highlight?,
    ) {
        jdbc.sql("delete from catalog_highlight where restaurant_id = ?").param(id).update()
        if (kind != null) {
            jdbc
                .sql("insert into catalog_highlight (restaurant_id, kind) values (?, ?)")
                .params(id, kind.value)
                .update()
        }
    }

    override fun storedPhoto(
        key: String,
        sourceUrl: String,
    ): String? =
        jdbc
            .sql("select stored_url from catalog_photo_copy where key = ? and source_url = ?")
            .params(key, sourceUrl)
            .query(String::class.java)
            .optional()
            .orElse(null)

    override fun recordPhoto(
        key: String,
        sourceUrl: String,
        storedUrl: String,
    ) {
        jdbc
            .sql(
                """
                insert into catalog_photo_copy (key, source_url, stored_url) values (?, ?, ?)
                on conflict (key) do update set source_url = excluded.source_url, stored_url = excluded.stored_url, copied_at = now()
                """.trimIndent(),
            ).params(key, sourceUrl, storedUrl)
            .update()
    }

    private data class TraitRow(
        val id: UUID,
        val priceLevel: Int?,
        val kind: String?,
        val slug: String?,
    )

    private data class HoursRow(
        val id: UUID,
        val timezone: String?,
        val interval: OpeningInterval?,
    )

    override fun exists(id: UUID): Boolean =
        jdbc
            .sql("select exists (select 1 from catalog_restaurant where id = ?)")
            .param(id)
            .query(Boolean::class.java)
            .single()

    override fun details(id: UUID): RestaurantDetails? {
        val row =
            jdbc
                .sql(
                    """
                    select r.id, r.slug, r.status, r.name, r.address, r.phone, r.website,
                           ST_Y(r.location::geometry) as lat, ST_X(r.location::geometry) as lng,
                           r.area_id, r.price_level, r.hero_photo_url, r.booking_url, r.booking_provider, r.price_range, r.menu_url, r.source, r.external_id,
                           r.verified_at, r.status_reason, r.published_at, a.name as area_name, c.timezone
                    from catalog_restaurant r
                    left join catalog_area a on a.id = r.area_id
                    left join catalog_city c on c.id = a.city_id
                    where r.id = ?
                    """.trimIndent(),
                ).param(id)
                .query { rs, _ -> Triple(rs.toRestaurant(), rs.getString("area_name"), rs.getString("timezone")) }
                .optional()
                .orElse(null) ?: return null
        val photos =
            jdbc
                .sql("select url from catalog_photo where restaurant_id = ? order by position")
                .param(id)
                .query(String::class.java)
                .list()
                .filterNotNull()
        val menuPhotos =
            jdbc
                .sql("select url from catalog_menu_photo where restaurant_id = ? order by position")
                .param(id)
                .query(String::class.java)
                .list()
                .filterNotNull()
        val dishes =
            jdbc
                .sql("select name, price_cents, photo_url from catalog_dish where restaurant_id = ? order by position")
                .param(id)
                .query { rs, _ -> Dish(rs.getString("name"), rs.getObject("price_cents") as Int?, rs.getString("photo_url")) }
                .list()
        return RestaurantDetails(
            restaurant = row.first,
            areaName = row.second,
            timezone = row.third,
            tags = restaurantTags(id),
            hours = OpeningHours(openingIntervals(id)),
            photoUrls = photos,
            menuPhotoUrls = menuPhotos,
            dishes = dishes,
        )
    }

    private fun restaurantTags(id: UUID): List<Tag> =
        jdbc
            .sql(
                "select t.id, t.kind, t.slug, t.label from catalog_restaurant_tag rt " +
                    "join catalog_tag t on t.id = rt.tag_id where rt.restaurant_id = ? order by t.kind, t.label",
            ).param(id)
            .query { rs, _ -> rs.toTag() }
            .list()

    private fun openingIntervals(id: UUID): List<OpeningInterval> =
        jdbc
            .sql(
                "select weekday, opens_minute, closes_minute from catalog_opening_hours " +
                    "where restaurant_id = ? order by weekday, opens_minute",
            ).param(id)
            .query { rs, _ -> OpeningInterval(rs.getInt("weekday"), rs.getInt("opens_minute"), rs.getInt("closes_minute")) }
            .list()

    override fun slugTaken(slug: String) =
        jdbc
            .sql("select exists (select 1 from catalog_restaurant where slug = ?)")
            .param(slug)
            .query(Boolean::class.java)
            .single()

    override fun insert(restaurant: NewRestaurant) {
        jdbc
            .sql("insert into catalog_restaurant (id, slug, name, source, external_id) values (?, ?, ?, ?, ?)")
            .params(restaurant.id, restaurant.slug, restaurant.name, restaurant.source, restaurant.externalId)
            .update()
    }

    override fun save(restaurant: Restaurant) {
        jdbc
            .sql(
                """
                update catalog_restaurant
                set name = :name, address = :address, phone = :phone, website = :website,
                    location = case when cast(:lat as double precision) is null then null
                                    else ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography end,
                    price_level = :priceLevel, booking_url = :bookingUrl, booking_provider = :bookingProvider,
                    price_range = :priceRange, menu_url = :menuUrl, hero_photo_url = :heroPhotoUrl, updated_at = now()
                where id = :id
                """.trimIndent(),
            ).param("name", restaurant.name)
            .param("address", restaurant.address)
            .param("phone", restaurant.phone)
            .param("website", restaurant.website)
            .param("lat", restaurant.location?.lat, java.sql.Types.DOUBLE)
            .param("lng", restaurant.location?.lng, java.sql.Types.DOUBLE)
            .param("priceLevel", restaurant.priceLevel, java.sql.Types.SMALLINT)
            .param("heroPhotoUrl", restaurant.heroPhotoUrl)
            .param("bookingUrl", restaurant.bookingUrl)
            .param("bookingProvider", restaurant.bookingProvider)
            .param("priceRange", restaurant.priceRange)
            .param("menuUrl", restaurant.menuUrl)
            .param("id", restaurant.id)
            .update()
    }

    override fun assignArea(id: UUID): String? =
        jdbc
            .sql(
                """
                update catalog_restaurant r
                set area_id = (select a.id from catalog_area a where ST_Covers(a.boundary, r.location::geometry) order by a.id limit 1),
                    updated_at = now()
                where r.id = ?
                returning r.area_id
                """.trimIndent(),
            ).param(id)
            .query(String::class.java)
            .optional()
            .orElse(null)

    override fun setStatus(
        id: UUID,
        status: RestaurantStatus,
        reason: String?,
    ) {
        jdbc
            .sql(
                """
                update catalog_restaurant
                set status = :status, status_reason = :reason, updated_at = now(),
                    published_at = case when :status = 'live' then coalesce(published_at, now()) else published_at end
                where id = :id
                """.trimIndent(),
            ).param("status", status.value)
            .param("reason", reason)
            .param("id", id)
            .update()
    }

    override fun replaceHours(
        id: UUID,
        hours: List<OpeningInterval>,
    ) {
        jdbc.sql("delete from catalog_opening_hours where restaurant_id = ?").param(id).update()
        hours.distinctBy { it.weekday to it.opensMinute }.forEach {
            jdbc
                .sql("insert into catalog_opening_hours (restaurant_id, weekday, opens_minute, closes_minute) values (?, ?, ?, ?)")
                .params(id, it.weekday, it.opensMinute, it.closesMinute)
                .update()
        }
    }

    override fun addTags(
        id: UUID,
        tagIds: Collection<UUID>,
    ) {
        tagIds.forEach {
            jdbc
                .sql("insert into catalog_restaurant_tag (restaurant_id, tag_id) values (?, ?) on conflict do nothing")
                .params(id, it)
                .update()
        }
    }

    override fun replaceTags(
        id: UUID,
        tagIds: Collection<UUID>,
    ) {
        jdbc.sql("delete from catalog_restaurant_tag where restaurant_id = ?").param(id).update()
        addTags(id, tagIds)
    }

    override fun replacePhotos(
        id: UUID,
        urls: List<String>,
    ) {
        jdbc.sql("delete from catalog_photo where restaurant_id = ?").param(id).update()
        urls.forEachIndexed { position, url ->
            jdbc
                .sql("insert into catalog_photo (restaurant_id, position, url) values (?, ?, ?)")
                .params(id, position, url)
                .update()
        }
    }

    override fun replaceMenuPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        jdbc.sql("delete from catalog_menu_photo where restaurant_id = ?").param(id).update()
        urls.forEachIndexed { position, url ->
            jdbc
                .sql("insert into catalog_menu_photo (restaurant_id, position, url) values (?, ?, ?)")
                .params(id, position, url)
                .update()
        }
    }

    override fun replaceDishes(
        id: UUID,
        dishes: List<Dish>,
    ) {
        jdbc.sql("delete from catalog_dish where restaurant_id = ?").param(id).update()
        dishes.forEachIndexed { position, dish ->
            jdbc
                .sql("insert into catalog_dish (restaurant_id, position, name, price_cents, photo_url) values (?, ?, ?, ?, ?)")
                .params(listOf(id, position, dish.name, dish.priceCents, dish.photoUrl))
                .update()
        }
    }

    override fun recordChange(
        id: UUID,
        source: String,
        fields: List<String>,
    ) {
        jdbc
            .sql("insert into catalog_restaurant_change (restaurant_id, source, fields) values (?, ?, ?)")
            .params(id, source, fields.toTypedArray())
            .update()
    }

    override fun markVerified(
        id: UUID,
        at: Instant,
        staleBefore: Instant,
    ) {
        jdbc
            .sql(
                "update catalog_restaurant set verified_at = greatest(verified_at, :at), " +
                    "review_due = review_due and greatest(verified_at, :at) < :staleBefore where id = :id",
            ).param("at", Timestamp.from(at))
            .param("staleBefore", Timestamp.from(staleBefore))
            .param("id", id)
            .update()
    }

    override fun flagUnverifiedSince(cutoff: Instant): Int =
        jdbc
            .sql(
                "update catalog_restaurant set review_due = true " +
                    "where status = 'live' and not review_due and (verified_at is null or verified_at < ?)",
            ).param(Timestamp.from(cutoff))
            .update()

    private fun ResultSet.toTag() =
        Tag(getObject("id", UUID::class.java), TagKind.fromValue(getString("kind")), getString("slug"), getString("label"))

    private fun ResultSet.toRestaurant(): Restaurant {
        val lat = getObject("lat") as Double?
        val lng = getObject("lng") as Double?
        return Restaurant(
            id = getObject("id", UUID::class.java),
            slug = getString("slug"),
            status = RestaurantStatus.fromValue(getString("status")),
            name = getString("name"),
            address = getString("address"),
            phone = getString("phone"),
            website = getString("website"),
            location = if (lat != null && lng != null) GeoPoint(lat, lng) else null,
            areaId = getString("area_id"),
            priceLevel = (getObject("price_level") as Number?)?.toInt(),
            heroPhotoUrl = getString("hero_photo_url"),
            bookingUrl = getString("booking_url"),
            bookingProvider = getString("booking_provider"),
            priceRange = getString("price_range"),
            menuUrl = getString("menu_url"),
            source = getString("source"),
            externalId = getString("external_id"),
            verifiedAt = getTimestamp("verified_at")?.toInstant(),
            statusReason = getString("status_reason"),
            publishedAt = getTimestamp("published_at")?.toInstant(),
        )
    }

    private companion object {
        const val DISTANCE_M = "distance_m"
        const val LIMIT = "limit"
        const val PATTERN = "pattern"
        const val STATUS = "status"
        const val SELECT_RESTAURANT =
            "select id, slug, status, name, address, phone, website, " +
                "ST_Y(location::geometry) as lat, ST_X(location::geometry) as lng, area_id, price_level, " +
                "hero_photo_url, booking_url, booking_provider, price_range, menu_url, source, external_id, verified_at, status_reason, published_at from catalog_restaurant"
    }
}

/** A LIKE pattern that matches [text] anywhere, with its wildcards escaped. */
private fun likePattern(text: String) = "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"
