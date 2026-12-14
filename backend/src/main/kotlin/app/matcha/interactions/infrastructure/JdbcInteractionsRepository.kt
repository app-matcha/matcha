package app.matcha.interactions.infrastructure

import app.matcha.interactions.Signal
import app.matcha.interactions.TasteSignal
import app.matcha.interactions.domain.InteractionsRepository
import app.matcha.interactions.domain.Swipe
import app.matcha.interactions.domain.SwipeAction
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.Timestamp
import java.time.Instant
import java.util.UUID

@Repository
class JdbcInteractionsRepository(
    private val jdbc: JdbcClient,
) : InteractionsRepository {
    override fun insert(swipe: Swipe): Boolean =
        jdbc
            .sql(
                "insert into interactions_swipe (id, user_id, restaurant_id, action, deck_id, position, dwell_ms, client_ts) " +
                    "values (?, ?, ?, ?, ?, ?, ?, ?) on conflict (id) do nothing",
            ).params(
                listOf(
                    swipe.id,
                    swipe.userId,
                    swipe.restaurantId,
                    swipe.action.value,
                    swipe.deckId,
                    swipe.position,
                    swipe.dwellMs,
                    Timestamp.from(swipe.clientTs),
                ),
            ).update() > 0

    override fun lockSwipe(
        id: UUID,
        userId: UUID,
    ): Swipe? =
        jdbc
            .sql(
                "select id, user_id, restaurant_id, action, deck_id, position, dwell_ms, client_ts, undone_at " +
                    "from interactions_swipe where id = ? and user_id = ? for update",
            ).params(id, userId)
            .query { rs, _ ->
                Swipe(
                    id = rs.getObject("id", UUID::class.java),
                    userId = rs.getObject("user_id", UUID::class.java),
                    restaurantId = rs.getObject("restaurant_id", UUID::class.java),
                    action = SwipeAction.entries.first { it.value == rs.getString("action") },
                    deckId = rs.getObject("deck_id", UUID::class.java),
                    position = rs.getObject("position") as Int?,
                    dwellMs = rs.getObject("dwell_ms") as Int?,
                    clientTs = rs.getTimestamp("client_ts").toInstant(),
                    undoneAt = rs.getTimestamp("undone_at")?.toInstant(),
                )
            }.optional()
            .orElse(null)

    override fun markUndone(
        id: UUID,
        at: Instant,
    ) {
        jdbc.sql("update interactions_swipe set undone_at = ? where id = ?").params(Timestamp.from(at), id).update()
    }

    override fun save(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean =
        jdbc
            .sql("insert into interactions_saved (user_id, restaurant_id) values (?, ?) on conflict do nothing")
            .params(userId, restaurantId)
            .update() > 0

    override fun unsave(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean =
        jdbc
            .sql("delete from interactions_saved where user_id = ? and restaurant_id = ?")
            .params(userId, restaurantId)
            .update() > 0

    override fun savedIds(userId: UUID): List<UUID> =
        jdbc
            .sql("select restaurant_id from interactions_saved where user_id = ? order by saved_at desc, restaurant_id")
            .param(userId)
            .query(UUID::class.java)
            .list()
            .filterNotNull()

    override fun reject(
        userId: UUID,
        restaurantId: UUID,
    ): Boolean =
        jdbc
            .sql("insert into interactions_rejection (user_id, restaurant_id) values (?, ?) on conflict do nothing")
            .params(userId, restaurantId)
            .update() > 0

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

    override fun hiddenFromDeck(
        userId: UUID,
        swipedSince: Instant,
    ): Set<UUID> =
        jdbc
            .sql(
                """
                select restaurant_id from interactions_swipe
                where user_id = ? and undone_at is null and action <> 'save' and created_at >= ?
                union
                select restaurant_id from interactions_saved where user_id = ?
                union
                select restaurant_id from interactions_rejection where user_id = ?
                """.trimIndent(),
            ).params(userId, Timestamp.from(swipedSince), userId, userId)
            .query(UUID::class.java)
            .set()
            .filterNotNull()
            .toSet()

    override fun skippedOnly(
        userId: UUID,
        swipedSince: Instant,
        skippedBefore: Instant,
    ): Set<UUID> =
        jdbc
            .sql(
                """
                select restaurant_id from interactions_swipe
                where user_id = ? and undone_at is null and created_at >= ?
                group by restaurant_id
                having bool_and(action = 'skip') and max(created_at) < ?
                except
                select restaurant_id from interactions_saved where user_id = ?
                except
                select restaurant_id from interactions_rejection where user_id = ?
                """.trimIndent(),
            ).params(userId, Timestamp.from(swipedSince), Timestamp.from(skippedBefore), userId, userId)
            .query(UUID::class.java)
            .set()
            .filterNotNull()
            .toSet()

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
