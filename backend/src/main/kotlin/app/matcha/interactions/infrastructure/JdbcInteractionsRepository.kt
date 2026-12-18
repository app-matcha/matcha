package app.matcha.interactions.infrastructure

import app.matcha.interactions.Signal
import app.matcha.interactions.TasteSignal
import app.matcha.interactions.domain.InteractionsRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.util.UUID

@Repository
class JdbcInteractionsRepository(
    private val jdbc: JdbcClient,
) : InteractionsRepository {
    override fun signals(userId: UUID): List<TasteSignal> =
        jdbc
            .sql(
                """
                select restaurant_id, action from interactions_swipe
                where user_id = ? and undone_at is null and action in ('like', 'skip')
                union all
                select restaurant_id, 'save' from interactions_saved where user_id = ?
                union all
                select restaurant_id, 'reject' from interactions_rejection where user_id = ?
                """.trimIndent(),
            ).params(userId, userId, userId)
            .query {
                rs,
                _,
                ->
                TasteSignal(rs.getObject("restaurant_id", UUID::class.java), Signal.valueOf(rs.getString("action").uppercase()))
            }.list()

    override fun deleteUser(userId: UUID) {
        jdbc.sql("delete from interactions_swipe where user_id = ?").param(userId).update()
        jdbc.sql("delete from interactions_saved where user_id = ?").param(userId).update()
        jdbc.sql("delete from interactions_rejection where user_id = ?").param(userId).update()
    }

    override fun mergeUser(
        from: UUID,
        into: UUID,
    ) {
        jdbc.sql("update interactions_swipe set user_id = ? where user_id = ?").params(into, from).update()
        jdbc
            .sql(
                "insert into interactions_saved (user_id, restaurant_id, saved_at) " +
                    "select ?, restaurant_id, saved_at from interactions_saved where user_id = ? on conflict do nothing",
            ).params(into, from)
            .update()
        jdbc.sql("delete from interactions_saved where user_id = ?").param(from).update()
        jdbc
            .sql(
                "insert into interactions_rejection (user_id, restaurant_id, rejected_at) " +
                    "select ?, restaurant_id, rejected_at from interactions_rejection where user_id = ? on conflict do nothing",
            ).params(into, from)
            .update()
        jdbc.sql("delete from interactions_rejection where user_id = ?").param(from).update()
    }
}
