package app.matcha.identity.infrastructure

import app.matcha.identity.domain.ClosedReason
import app.matcha.identity.domain.Profile
import app.matcha.identity.domain.ProfileRepository
import app.matcha.identity.domain.UsernameTakenException
import org.springframework.dao.DuplicateKeyException
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.util.UUID

@Repository
class JdbcProfileRepository(
    private val jdbc: JdbcClient,
) : ProfileRepository {
    override fun createIfMissing(
        userId: UUID,
        isGuest: Boolean,
    ) {
        jdbc
            .sql("insert into identity_profile (user_id, is_guest) values (?, ?) on conflict (user_id) do nothing")
            .params(userId, isGuest)
            .update()
    }

    override fun lock(userId: UUID): Profile? = lockAll(listOf(userId)).singleOrNull()

    override fun lockAll(userIds: Collection<UUID>): List<Profile> =
        jdbc
            .sql(
                "select user_id, is_guest, name, username, home_area_id, member_since, onboarded_at " +
                    "from identity_profile where user_id in (:ids) order by user_id for update",
            ).param("ids", userIds)
            .query { rs, _ -> rs.toProfile() }
            .list()

    override fun isClosed(userId: UUID) =
        jdbc
            .sql("select exists (select 1 from identity_closed_account where user_id = ?)")
            .param(userId)
            .query(Boolean::class.java)
            .single()

    override fun close(
        userId: UUID,
        reason: ClosedReason,
    ) {
        jdbc
            .sql("insert into identity_closed_account (user_id, reason) values (?, ?) on conflict (user_id) do nothing")
            .params(userId, reason.value)
            .update()
    }

    override fun save(profile: Profile) {
        try {
            jdbc
                .sql(
                    "update identity_profile set is_guest = :isGuest, name = :name, username = :username, " +
                        "home_area_id = :homeAreaId, onboarded_at = :onboardedAt, updated_at = now() where user_id = :userId",
                ).param("isGuest", profile.isGuest)
                .param("name", profile.name)
                .param("username", profile.username)
                .param("homeAreaId", profile.homeAreaId)
                .param("onboardedAt", profile.onboardedAt?.let(Timestamp::from))
                .param("userId", profile.userId)
                .update()
        } catch (e: DuplicateKeyException) {
            throw UsernameTakenException(e)
        }
    }

    override fun usernameTaken(
        username: String,
        exceptUserId: UUID,
    ) = jdbc
        .sql("select exists (select 1 from identity_profile where lower(username) = lower(?) and user_id <> ?)")
        .params(username, exceptUserId)
        .query(Boolean::class.java)
        .single()

    override fun delete(userId: UUID) =
        jdbc
            .sql("delete from identity_profile where user_id = ?")
            .param(userId)
            .update() > 0

    private fun ResultSet.toProfile() =
        Profile(
            userId = getObject("user_id", UUID::class.java),
            isGuest = getBoolean("is_guest"),
            name = getString("name"),
            username = getString("username"),
            homeAreaId = getString("home_area_id"),
            memberSince = getDate("member_since").toLocalDate(),
            onboardedAt = getTimestamp("onboarded_at")?.toInstant(),
        )
}
