package app.matcha.support

import app.matcha.catalog.domain.PhotoStore
import org.springframework.boot.test.context.TestComponent
import org.springframework.context.annotation.Primary
import java.util.concurrent.ConcurrentLinkedQueue

/**
 * Stands in for Supabase Storage in integration tests and records every key. Tests share one application, so filter
 * by your own place ids.
 */
@TestComponent
@Primary
class RecordingPhotoStore : PhotoStore {
    private val copies = ConcurrentLinkedQueue<String>()
    private val uploads = ConcurrentLinkedQueue<String>()

    /** Every key a photo was copied under, in order. */
    val copied: List<String> get() = copies.toList()

    /** Every key a photo was uploaded under, in order. */
    val uploaded: List<String> get() = uploads.toList()

    override fun copy(
        key: String,
        sourceUrl: String,
    ): String {
        copies.add(key)
        return "https://photos.test/$key"
    }

    override fun upload(
        key: String,
        bytes: ByteArray,
        contentType: String,
    ): String {
        uploads.add(key)
        return "https://photos.test/$key.${contentType.substringAfter('/')}"
    }
}
