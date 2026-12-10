package app.matcha.platform.events

import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.kafka.config.TopicBuilder
import org.springframework.kafka.core.KafkaAdmin
import java.time.Duration

@ConfigurationProperties("matcha.kafka.topics")
data class KafkaTopicProperties(
    val partitions: Int = 6,
    val replicas: Int = 1,
    val retention: Duration = Duration.ofDays(30),
)

/** Creates the module topics at startup if they are missing. Existing topics are left as they are. */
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
                        .replicas(properties.replicas)
                        .config("retention.ms", properties.retention.toMillis().toString())
                        .build()
                }.toTypedArray(),
        )
}
