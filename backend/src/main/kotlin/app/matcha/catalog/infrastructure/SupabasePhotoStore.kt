package app.matcha.catalog.infrastructure

import app.matcha.catalog.domain.PhotoStore
import app.matcha.platform.security.SupabaseProperties
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatusCode
import org.springframework.http.MediaType
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import java.net.URI

@Component
class SupabasePhotoStore(
    private val supabase: SupabaseProperties,
    builder: RestClient.Builder,
) : PhotoStore {
    private val log = LoggerFactory.getLogger(javaClass)
    private val storage = builder.baseUrl("${supabase.url.trimEnd('/')}/storage/v1").build()
    private val web = RestClient.create()
    private var bucketReady = false

    override fun copy(
        key: String,
        sourceUrl: String,
    ): String? {
        if (supabase.serviceRoleKey.isBlank()) return null
        val photo =
            runCatching {
                web
                    .get()
                    .uri(URI.create(sourceUrl))
                    .retrieve()
                    .toEntity(ByteArray::class.java)
            }.getOrElse {
                log.warn("Photo for {} could not be downloaded: {}", key, it.message)
                return null
            }
        val bytes = photo.body ?: return null
        val type = photo.headers.contentType?.takeIf { it.type == "image" } ?: return null
        return upload(key, bytes, type.toString())
    }

    override fun upload(
        key: String,
        bytes: ByteArray,
        contentType: String,
    ): String? {
        if (supabase.serviceRoleKey.isBlank()) return null
        val type = MediaType.parseMediaType(contentType)
        ensureBucket()
        val path = "$key.${type.subtype.substringBefore('+')}"
        storage
            .post()
            .uri("/object/{bucket}/{path}", BUCKET, path)
            .auth()
            .header("x-upsert", "true")
            .contentType(type)
            .body(bytes)
            .retrieve()
            .toBodilessEntity()
        return "${supabase.url.trimEnd('/')}/storage/v1/object/public/$BUCKET/$path"
    }

    private fun ensureBucket() {
        if (bucketReady) return
        storage
            .post()
            .uri("/bucket")
            .auth()
            .contentType(MediaType.APPLICATION_JSON)
            .body(mapOf("id" to BUCKET, "name" to BUCKET, "public" to true))
            .retrieve()
            .onStatus(HttpStatusCode::is4xxClientError) { _, _ -> }
            .toBodilessEntity()
        bucketReady = true
    }

    private fun RestClient.RequestBodySpec.auth() =
        header("apikey", supabase.serviceRoleKey)
            .apply { if (supabase.serviceRoleKey.startsWith("eyJ")) header("Authorization", "Bearer ${supabase.serviceRoleKey}") }

    companion object {
        const val BUCKET = "restaurant-photos"
    }
}
