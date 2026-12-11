package app.matcha.discovery.domain

import java.util.UUID

interface CravingRepository {
    fun cravings(userId: UUID): List<String>

    fun set(
        userId: UUID,
        cravings: List<String>,
    )

    fun deleteUser(userId: UUID)

    fun mergeUser(
        from: UUID,
        into: UUID,
    )
}
