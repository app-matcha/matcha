package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.Tag
import app.matcha.catalog.domain.TagRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Reads catalog_tag. */
@Repository
class JdbcTagRepository(
    private val jdbc: JdbcClient,
) : TagRepository {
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
}
