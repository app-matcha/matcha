package app.matcha.platform.events

import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.kafka.config.TopicBuilder
import org.springframework.kafka.core.KafkaAdmin
import java.time.Duration

private const val DEFAULT_PARTITIONS = 6
private const val DEFAULT_RETENTION_DAYS = 30L

@ConfigurationProperties("matcha.kafka.topics")
data class KafkaTopicProperties(
    val partitions: Int = DEFAULT_PARTITIONS,
    val replicas: Int? = null,
    val retention: Duration = Duration.ofDays(DEFAULT_RETENTION_DAYS),
)

@Configuration(proxyBeanMethods = false)
class KafkaTopics {
    @Bean
    fun matchaTopics(properties: KafkaTopicProperties): KafkaAdmin.NewTopics =
        KafkaAdmin.NewTopics(
            *Topic.entries
                .map {
                    TopicBuilder
                        .name(it.address)
                        .partitions(properties.partitions)
                        .apply { properties.replicas?.let { replicas(it) } }
                        .config("retention.ms", properties.retention.toMillis().toString())
                        .build()
                }.toTypedArray(),
        )
}
