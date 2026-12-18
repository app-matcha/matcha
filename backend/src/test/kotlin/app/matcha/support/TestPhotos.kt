package app.matcha.support

import app.matcha.catalog.domain.PhotoStore
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Primary
import java.util.concurrent.ConcurrentLinkedQueue

// NOTE: shared by every integration test. A test that declares its own beans gets its own Spring
// context, and each context starts Postgres and Kafka again.
@TestConfiguration(proxyBeanMethods = false)
class TestPhotos {
    @Bean
    @Primary
    fun photoStore() =
        object : PhotoStore {
            override fun copy(
                key: String,
                sourceUrl: String,
            ): String {
                copied.add(key)
                return "https://photos.test/$key"
            }

            override fun upload(
                key: String,
                bytes: ByteArray,
                contentType: String,
            ): String {
                uploaded.add(key)
                return "https://photos.test/$key.${contentType.substringAfter('/')}"
            }
        }

    companion object {
        /** Every key a photo was copied under, in order. Filter by your own place ids: tests share it. */
        val copied = ConcurrentLinkedQueue<String>()

        /** Every key a photo was uploaded under, in order. */
        val uploaded = ConcurrentLinkedQueue<String>()
    }
}
