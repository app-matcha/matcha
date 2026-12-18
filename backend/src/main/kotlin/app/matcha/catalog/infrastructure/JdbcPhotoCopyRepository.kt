package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.PhotoCopyRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Keeps catalog_photo_copy. */
@Repository
class JdbcPhotoCopyRepository(
    private val jdbc: JdbcClient,
) : PhotoCopyRepository {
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
}
