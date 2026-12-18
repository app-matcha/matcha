package app.matcha.support

import app.matcha.identity.domain.AuthAccounts
import org.springframework.boot.test.context.TestComponent
import org.springframework.context.annotation.Primary
import java.util.UUID
import java.util.concurrent.ConcurrentLinkedQueue

/** Stands in for Supabase Auth in integration tests and records which sign-in accounts were deleted. */
@TestComponent
@Primary
class RecordingAuthAccounts : AuthAccounts {
    private val deletions = ConcurrentLinkedQueue<UUID>()

    /** Every user whose sign-in account was deleted, in order. */
    val deleted: List<UUID> get() = deletions.toList()

    override fun delete(userId: UUID) {
        deletions.add(userId)
    }
}
