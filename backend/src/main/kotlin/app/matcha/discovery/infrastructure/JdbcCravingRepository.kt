package app.matcha.discovery.infrastructure

import app.matcha.discovery.domain.CravingRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.util.UUID

@Repository
class JdbcCravingRepository(
    private val jdbc: JdbcClient,
) : CravingRepository {
    override fun cravings(userId: UUID): List<String> =
        jdbc
            .sql("select unnest(cravings) from discovery_craving where user_id = ?")
            .param(userId)
            .query(String::class.java)
            .list()
            .filterNotNull()

    override fun set(
        userId: UUID,
        cravings: List<String>,
    ) {
        jdbc
            .sql(
                "insert into discovery_craving (user_id, cravings) values (?, cast(? as text[])) " +
                    "on conflict (user_id) do update set cravings = excluded.cravings, updated_at = now()",
            ).params(userId, cravings.joinToString(separator = ",", prefix = "{", postfix = "}"))
            .update()
    }

    override fun deleteUser(userId: UUID) {
        jdbc.sql("delete from discovery_craving where user_id = ?").param(userId).update()
    }

    override fun mergeUser(
        from: UUID,
        into: UUID,
    ) {
        jdbc
            .sql(
                "insert into discovery_craving (user_id, cravings) select ?, cravings from discovery_craving " +
                    "where user_id = ? on conflict do nothing",
            ).params(into, from)
            .update()
        jdbc.sql("delete from discovery_craving where user_id = ?").param(from).update()
    }
}
