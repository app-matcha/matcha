package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.Highlight
import app.matcha.catalog.domain.HighlightRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Keeps catalog_highlight. */
@Repository
class JdbcHighlightRepository(
    private val jdbc: JdbcClient,
) : HighlightRepository {
    override fun highlights(ids: Collection<UUID>): Map<UUID, Highlight> {
        if (ids.isEmpty()) return emptyMap()
        return jdbc
            .sql("select restaurant_id, kind from catalog_highlight where restaurant_id = any(cast(:ids as uuid[]))")
            .param("ids", arrayLiteral(ids))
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

    override fun replaceHighlights(highlights: Map<UUID, Highlight>) {
        jdbc.sql("delete from catalog_highlight").update()
        highlights.forEach { (id, kind) ->
            jdbc
                .sql("insert into catalog_highlight (restaurant_id, kind) values (?, ?)")
                .params(id, kind.value)
                .update()
        }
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
}
