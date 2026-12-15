package app.matcha.support

import app.matcha.catalog.domain.PhotoStore
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Primary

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
            ) = "https://photos.test/$key"
        }
}
