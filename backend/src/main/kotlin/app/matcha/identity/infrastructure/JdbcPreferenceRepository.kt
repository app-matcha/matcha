package app.matcha.identity.infrastructure

import app.matcha.identity.domain.Dietary
import app.matcha.identity.domain.PreferenceRepository
import app.matcha.identity.domain.Preferences
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.util.UUID

@Repository
class JdbcPreferenceRepository(
    private val jdbc: JdbcClient,
) : PreferenceRepository {
    override fun preferences(userId: UUID): Preferences =
        jdbc
            .sql(
                "select cravings, dietary, price_levels, notifications_enabled, use_location " +
                    "from identity_preferences where user_id = ?",
            ).param(userId)
            .query { rs, _ ->
                Preferences(
                    cravings = rs.items("cravings").filterIsInstance<String>(),
                    dietary = rs.items("dietary").filterIsInstance<String>().mapNotNull(Dietary::fromValue),
                    priceLevels = rs.items("price_levels").filterIsInstance<Number>().map { it.toInt() },
                    areNotificationsEnabled = rs.getBoolean("notifications_enabled"),
                    isUsingLocation = rs.getBoolean("use_location"),
                )
            }.optional()
            .orElseGet { Preferences() }

    override fun savePreferences(
        userId: UUID,
        preferences: Preferences,
    ) {
        jdbc
            .sql(
                """
                insert into identity_preferences (user_id, cravings, dietary, price_levels, notifications_enabled, use_location)
                values (?, ?, ?, ?, ?, ?)
                on conflict (user_id) do update set
                    cravings = excluded.cravings,
                    dietary = excluded.dietary,
                    price_levels = excluded.price_levels,
                    notifications_enabled = excluded.notifications_enabled,
                    use_location = excluded.use_location,
                    updated_at = now()
                """.trimIndent(),
            ).params(
                userId,
                preferences.cravings.toTypedArray(),
                preferences.dietary.map { it.value }.toTypedArray(),
                preferences.priceLevels.toTypedArray(),
                preferences.areNotificationsEnabled,
                preferences.isUsingLocation,
            ).update()
    }

    private fun ResultSet.items(column: String): List<Any?> = (getArray(column).array as Array<*>).toList()
}
