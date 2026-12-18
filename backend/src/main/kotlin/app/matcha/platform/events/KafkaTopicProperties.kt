package app.matcha.platform.events

import org.springframework.boot.context.properties.ConfigurationProperties
import java.time.Duration

/** How the topics the outbox writes to are created: partitions, replicas and how long records are kept. */
@ConfigurationProperties("matcha.kafka.topics")
data class KafkaTopicProperties(
    /** Partitions per topic; records with one key always go to the same partition. */
    val partitions: Int = DEFAULT_PARTITIONS,
    /** Replicas per partition; null leaves it to the broker's default. */
    val replicas: Int? = null,
    /** How long a topic keeps its records. */
    val retention: Duration = Duration.ofDays(DEFAULT_RETENTION_DAYS),
) {
    private companion object {
        const val DEFAULT_PARTITIONS = 6
        const val DEFAULT_RETENTION_DAYS = 30L
    }
}
