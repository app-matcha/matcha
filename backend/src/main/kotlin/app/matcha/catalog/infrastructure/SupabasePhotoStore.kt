package app.matcha.catalog.infrastructure

import app.matcha.catalog.domain.PhotoStorageUnavailableException
import app.matcha.catalog.domain.PhotoStore
import app.matcha.platform.security.SupabaseProperties
import app.matcha.platform.security.SupabaseServiceKey
import org.slf4j.LoggerFactory
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.stereotype.Component
import org.springframework.web.client.HttpClientErrorException
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import tools.jackson.core.JacksonException
import tools.jackson.databind.json.JsonMapper
import java.net.URI

/** Keeps photos in the public `restaurant-photos` bucket of Supabase Storage. */
@Component
class SupabasePhotoStore(
    supabase: SupabaseProperties,
    builder: RestClient.Builder,
    private val json: JsonMapper,
) : PhotoStore {
    private val log = LoggerFactory.getLogger(javaClass)
    private val key = SupabaseServiceKey(supabase.serviceRoleKey)
    private val storageUrl = "${supabase.url.trimEnd('/')}/storage/v1"
    private val storage = builder.baseUrl(storageUrl).build()
    private val web = RestClient.create()

    // NOTE: a failed creation is not remembered, so the next photo tries again.
    private val bucket by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        createBucket()
        BUCKET
    }

    override fun copy(
        key: String,
        sourceUrl: String,
    ): String? {
        requireStorage()
        val photo = download(key = key, sourceUrl = sourceUrl)
        val bytes = photo?.body
        val type = photo?.run { headers.contentType }?.takeIf { it.type == "image" }
        return if (bytes == null || type == null) null else upload(key = key, bytes = bytes, contentType = type.toString())
    }

    private fun download(
        key: String,
        sourceUrl: String,
    ): ResponseEntity<ByteArray>? =
        try {
            web
                .get()
                .uri(URI.create(sourceUrl))
                .retrieve()
                .toEntity(ByteArray::class.java)
        } catch (e: RestClientException) {
            log.warn("Photo for {} could not be downloaded: {}", key, e.message)
            null
        }

    override fun upload(
        key: String,
        bytes: ByteArray,
        contentType: String,
    ): String {
        requireStorage()
        val type = MediaType.parseMediaType(contentType)
        val path = "$key.${type.subtype.substringBefore('+')}"
        storage
            .post()
            .uri("/object/{bucket}/{path}", bucket, path)
            .headers(this.key::authorize)
            .header("x-upsert", "true")
            .contentType(type)
            .body(bytes)
            .retrieve()
            .toBodilessEntity()
        return "$storageUrl/object/public/$bucket/$path"
    }

    private fun requireStorage() {
        if (!key.isSet) throw PhotoStorageUnavailableException()
    }

    // Creates the public bucket. One that already exists is fine; any other refusal fails the upload.
    private fun createBucket() {
        try {
            storage
                .post()
                .uri("/bucket")
                .headers(key::authorize)
                .contentType(MediaType.APPLICATION_JSON)
                .body(mapOf("id" to BUCKET, "name" to BUCKET, "public" to true))
                .retrieve()
                .toBodilessEntity()
        } catch (e: HttpClientErrorException) {
            if (!isDuplicate(e)) throw e
        }
    }

    // NOTE: Storage answers a bucket that exists with 409, or, in older versions, with 400 and "statusCode": "409" in the body.
    private fun isDuplicate(e: HttpClientErrorException): Boolean {
        if (e.statusCode == HttpStatus.CONFLICT) return true
        val body =
            try {
                json.readTree(e.responseBodyAsString)
            } catch (ignored: JacksonException) {
                return false
            }
        return body.path("statusCode").asString("") == HttpStatus.CONFLICT.value().toString()
    }

    private companion object {
        const val BUCKET = "restaurant-photos"
    }
}
