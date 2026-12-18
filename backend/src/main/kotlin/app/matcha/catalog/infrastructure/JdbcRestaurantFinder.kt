package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.OpeningHours
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantDetails
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.catalog.domain.RestaurantStatus
import app.matcha.catalog.domain.Tag
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.Types
import java.util.UUID

/** Reads restaurants and what they list, without locks. */
@Repository
class JdbcRestaurantFinder(
    private val jdbc: JdbcClient,
) : RestaurantFinder {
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
                .query { rs, _ -> Triple(first = rs.toRestaurant(), second = rs.getString("area_name"), third = rs.getString("timezone")) }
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
                .query { rs, _ -> Dish(rs.getString("name"), rs.intOrNull("price_cents"), rs.getString("photo_url")) }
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

    override fun exists(id: UUID): Boolean =
        jdbc
            .sql("select exists (select 1 from catalog_restaurant where id = ?)")
            .param(id)
            .query(Boolean::class.java)
            .single()

    override fun idBySlug(slug: String): UUID? =
        jdbc
            .sql("select id from catalog_restaurant where slug = ?")
            .param(slug)
            .query(UUID::class.java)
            .optional()
            .orElse(null)

    override fun findBySource(
        source: String,
        externalId: String,
    ): Restaurant? =
        jdbc
            .sql("$SELECT_RESTAURANT where source = ? and external_id = ?")
            .params(source, externalId)
            .query { rs, _ -> rs.toRestaurant() }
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
                ).param("ids", arrayLiteral(ids))
                .query { rs, _ ->
                    TraitRow(
                        id = rs.getObject("id", UUID::class.java),
                        priceLevel = rs.intOrNull("price_level"),
                        kind = rs.getString("kind"),
                        slug = rs.getString("slug"),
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
                ?.let(::containsLikePattern)
        val total =
            jdbc
                .sql("select count(*) from catalog_restaurant r $where")
                .param(STATUS, status?.value, Types.VARCHAR)
                .param(PATTERN, pattern, Types.VARCHAR)
                .query(Int::class.java)
                .single()
        val ids =
            jdbc
                .sql("select r.id from catalog_restaurant r $where order by r.updated_at desc, r.name limit :limit offset :offset")
                .param(STATUS, status?.value, Types.VARCHAR)
                .param(PATTERN, pattern, Types.VARCHAR)
                .param(LIMIT, limit)
                .param("offset", offset)
                .query { rs, _ -> rs.getObject("id", UUID::class.java) }
                .list()
        return total to ids
    }

    private data class TraitRow(
        val id: UUID,
        val priceLevel: Int?,
        val kind: String?,
        val slug: String?,
    )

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
            .query {
                rs,
                _,
                ->
                OpeningInterval(
                    weekday = rs.getInt("weekday"),
                    opensMinute = rs.getInt("opens_minute"),
                    closesMinute = rs.getInt("closes_minute"),
                )
            }.list()
}
