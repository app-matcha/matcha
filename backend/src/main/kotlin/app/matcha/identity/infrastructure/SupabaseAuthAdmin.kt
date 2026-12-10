package app.matcha.identity.infrastructure

import app.matcha.identity.UserDeleted
import app.matcha.platform.security.SupabaseProperties
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.modulith.events.ApplicationModuleListener
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientResponseException
import java.util.UUID

@Component
class SupabaseAuthAdmin(
    private val supabase: SupabaseProperties,
    builder: RestClient.Builder,
) {
    private val log = LoggerFactory.getLogger(javaClass)
    private val client = builder.baseUrl("${supabase.issuer}/admin").build()

    @ApplicationModuleListener
    fun on(event: UserDeleted) = deleteAuthUser(event.userId)

    fun deleteAuthUser(userId: UUID) {
        if (supabase.serviceRoleKey.isBlank()) {
            log.warn("SUPABASE_SERVICE_ROLE_KEY is not set; auth user {} was not deleted", userId)
            return
        }
        try {
            client
                .delete()
                .uri("/users/{id}", userId)
                .header("apikey", supabase.serviceRoleKey)
                .apply { if (supabase.serviceRoleKey.startsWith("eyJ")) header("Authorization", "Bearer ${supabase.serviceRoleKey}") }
                .retrieve()
                .toBodilessEntity()
        } catch (e: RestClientResponseException) {
            if (e.statusCode != HttpStatus.NOT_FOUND) throw e
        }
    }
}
