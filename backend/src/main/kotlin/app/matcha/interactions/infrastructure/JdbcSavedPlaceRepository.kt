package app.matcha.interactions.infrastructure

import app.matcha.interactions.domain.SavedPlaceRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.util.UUID

@Repository
class JdbcSavedPlaceRepository(
    private val jdbc: JdbcClient,
) : SavedPlaceRepository {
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
}
