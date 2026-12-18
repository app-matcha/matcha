package app.matcha.platform.events

import org.springframework.boot.context.properties.ConfigurationProperties
import java.time.Duration

/** How the outbox retries failed publications and how long it keeps sent ones. */
@ConfigurationProperties("matcha.outbox")
data class OutboxProperties(
    /** How long a failed publication waits before it is sent again. */
    val retryAfter: Duration = Duration.ofSeconds(DEFAULT_RETRY_AFTER_SECONDS),
    /** The most failed publications one retry sends. */
    val batchSize: Int = DEFAULT_BATCH_SIZE,
    /** How long sent publications stay in the archive. */
    val retention: Duration = Duration.ofDays(DEFAULT_RETENTION_DAYS),
) {
    private companion object {
        const val DEFAULT_RETRY_AFTER_SECONDS = 30L
        const val DEFAULT_BATCH_SIZE = 100
        const val DEFAULT_RETENTION_DAYS = 30L
    }
}
