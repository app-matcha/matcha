package app.matcha.contracts

import app.matcha.support.Contracts
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.util.UUID

class ContractsTest {
    private val userId = UUID.randomUUID()

    private fun envelope(
        id: String = UUID.randomUUID().toString(),
        type: String = "user.onboarded",
        occurredAt: String = "2026-12-10T18:00:00Z",
        payload: String = """{"is_guest":true,"home_area_id":"baixa"}""",
    ) = """{"id":"$id","type":"$type","version":1,"occurred_at":"$occurredAt","actor_id":"$userId",""" +
        """"aggregate":{"type":"user","id":"$userId"},"payload":$payload}"""

    @Test
    fun `a valid event passes its message schema`() {
        assertThat(Contracts.validateEvent(envelope())).isEmpty()
    }

    @Test
    fun `formats are enforced`() {
        assertThat(Contracts.validateEvent(envelope(id = "not-a-uuid"))).isNotEmpty
        assertThat(Contracts.validateEvent(envelope(occurredAt = "yesterday"))).isNotEmpty
    }

    @Test
    fun `payload fields are checked against the message's own schema`() {
        assertThat(Contracts.validateEvent(envelope(payload = """{"is_guest":"yes"}"""))).isNotEmpty
    }

    @Test
    fun `unknown event types are refused`() {
        assertThat(Contracts.validateEvent(envelope(type = "user.teleported"))).isNotEmpty
    }
}
