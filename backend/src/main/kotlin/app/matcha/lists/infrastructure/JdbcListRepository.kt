package app.matcha.lists.infrastructure

import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ItemLayout
import app.matcha.lists.domain.ListItem
import app.matcha.lists.domain.ListKind
import app.matcha.lists.domain.ListRepository
import app.matcha.lists.domain.ListStatus
import app.matcha.lists.domain.PhotoRef
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.Date
import java.sql.ResultSet
import java.sql.Timestamp
import java.util.UUID

@Repository
class JdbcListRepository(
    private val jdbc: JdbcClient,
) : ListRepository {
    override fun idBySlug(slug: String): UUID? =
        jdbc
            .sql("select id from lists_list where slug = ?")
            .param(slug)
            .query(UUID::class.java)
            .optional()
            .orElse(null)

    override fun save(list: CuratedList) {
        jdbc
            .sql(
                """
                insert into lists_list (id, slug, city_id, kind, status, title, lede, closing, cover, starts_at, ends_at,
                                        badge_slug, featured, position, checked_on, issues)
                values (:id, :slug, :city, :kind, :status, :title, :lede, :closing, :cover, :startsAt, :endsAt,
                        :badge, :featured, :position, :checkedOn, string_to_array(:issues, E'\n'))
                on conflict (id) do update
                set slug = excluded.slug, city_id = excluded.city_id, kind = excluded.kind, status = excluded.status,
                    title = excluded.title, lede = excluded.lede, closing = excluded.closing, cover = excluded.cover,
                    starts_at = excluded.starts_at, ends_at = excluded.ends_at, badge_slug = excluded.badge_slug,
                    featured = excluded.featured, position = excluded.position, checked_on = excluded.checked_on,
                    issues = excluded.issues, updated_at = now()
                """.trimIndent(),
            ).param("id", list.id)
            .param("slug", list.slug)
            .param("city", list.cityId)
            .param("kind", list.kind.value)
            .param("status", list.status.value)
            .param("title", list.title)
            .param("lede", list.lede)
            .param("closing", list.closing)
            .param("cover", list.cover?.let { "${it.restaurantRef}/${it.number}" })
            .param("startsAt", list.startsAt?.let(Timestamp::from))
            .param("endsAt", list.endsAt?.let(Timestamp::from))
            .param("badge", list.badgeSlug)
            .param("featured", list.isFeatured)
            .param(POSITION, list.position)
            .param("checkedOn", list.checkedOn?.let(Date::valueOf))
            .param("issues", list.issues.joinToString("\n") { it.replace(oldChar = '\n', newChar = ' ') })
            .update()
        saveItems(list)
    }

    private fun saveItems(list: CuratedList) {
        jdbc
            .sql("delete from lists_item where list_id = ?")
            .param(list.id)
            .update()
        list.items.forEach { item ->
            jdbc
                .sql(
                    """
                    insert into lists_item (list_id, position, restaurant_id, restaurant_ref, place_id, name, tag, blurb,
                                            order_line, layout, photos)
                    values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, string_to_array(?, ',')::smallint[])
                    """.trimIndent(),
                ).params(
                    listOf(
                        list.id,
                        item.position,
                        item.restaurantId,
                        item.restaurantRef,
                        item.placeId,
                        item.name,
                        item.tag,
                        item.blurb,
                        item.orderLine,
                        item.layout.value,
                        item.photos.joinToString(","),
                    ),
                ).update()
        }
    }

    override fun bySlug(slug: String): CuratedList? =
        jdbc
            .sql("$SELECT_LIST where slug = ?")
            .param(slug)
            .query { rs, _ -> list(rs) }
            .optional()
            .orElse(null)
            ?.let { it.copy(items = items(it.id)) }

    override fun live(cityId: String): List<CuratedList> =
        jdbc
            .sql("$SELECT_LIST where city_id = ? and status = 'live' order by featured desc, position, title")
            .param(cityId)
            .query { rs, _ -> list(rs) }
            .list()
            .map { it.copy(items = items(it.id)) }

    override fun all(): List<CuratedList> =
        jdbc
            .sql("$SELECT_LIST order by city_id, status, featured desc, position, title")
            .query { rs, _ -> list(rs) }
            .list()
            .map { it.copy(items = items(it.id)) }

    override fun delete(slug: String): Boolean =
        jdbc
            .sql("delete from lists_list where slug = ?")
            .param(slug)
            .update() > 0

    private fun items(listId: UUID): List<ListItem> =
        jdbc
            .sql(
                "select position, restaurant_id, restaurant_ref, place_id, name, tag, blurb, order_line, layout, " +
                    "array_to_string(photos, ',') as photos from lists_item where list_id = ? order by position",
            ).param(listId)
            .query { rs, _ ->
                ListItem(
                    position = rs.getInt(POSITION),
                    restaurantId = rs.getObject("restaurant_id", UUID::class.java),
                    restaurantRef = rs.getString("restaurant_ref"),
                    placeId = rs.getString("place_id"),
                    name = rs.getString("name"),
                    tag = rs.getString("tag"),
                    blurb = rs.getString("blurb"),
                    orderLine = rs.getString("order_line"),
                    layout = requireNotNull(ItemLayout.fromValue(rs.getString("layout"))),
                    photos =
                        rs
                            .getString("photos")
                            .split(',')
                            .mapNotNull { it.trim().toIntOrNull() },
                )
            }.list()

    private fun list(rs: ResultSet) =
        CuratedList(
            id = rs.getObject("id", UUID::class.java),
            slug = rs.getString("slug"),
            cityId = rs.getString("city_id"),
            kind = requireNotNull(ListKind.fromValue(rs.getString("kind"))),
            status = requireNotNull(ListStatus.fromValue(rs.getString("status"))),
            title = rs.getString("title"),
            lede = rs.getString("lede"),
            closing = rs.getString("closing"),
            cover = rs.getString("cover")?.let(PhotoRef::parse),
            startsAt = rs.getTimestamp("starts_at")?.toInstant(),
            endsAt = rs.getTimestamp("ends_at")?.toInstant(),
            badgeSlug = rs.getString("badge_slug"),
            isFeatured = rs.getBoolean("featured"),
            position = rs.getInt(POSITION),
            checkedOn = rs.getDate("checked_on")?.toLocalDate(),
            issues = (rs.getArray("issues").array as Array<*>).filterIsInstance<String>(),
            items = emptyList(),
        )

    private companion object {
        const val POSITION = "position"
        const val SELECT_LIST =
            "select id, slug, city_id, kind, status, title, lede, closing, cover, starts_at, ends_at, badge_slug, featured, " +
                "position, checked_on, issues from lists_list"
    }
}
