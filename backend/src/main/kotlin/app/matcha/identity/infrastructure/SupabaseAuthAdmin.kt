package app.matcha.identity.infrastructure

import app.matcha.identity.domain.AuthAccounts
import app.matcha.platform.security.SupabaseProperties
import app.matcha.platform.security.SupabaseServiceKey
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import java.util.UUID

/** Deletes Supabase Auth users through the Auth admin API, with the service role key. */
@Component
class SupabaseAuthAdmin(
    supabase: SupabaseProperties,
    builder: RestClient.Builder,
) : AuthAccounts {
    private val key = SupabaseServiceKey(supabase.serviceRoleKey)
    private val client = builder.baseUrl("${supabase.issuer}/admin").build()

    override fun delete(userId: UUID) {
        client
            .delete()
            .uri("/users/{id}", userId)
            .headers(key::authorize)
            .retrieve()
            .onStatus({ it == HttpStatus.NOT_FOUND }) { _, _ -> }
            .toBodilessEntity()
    }
}
