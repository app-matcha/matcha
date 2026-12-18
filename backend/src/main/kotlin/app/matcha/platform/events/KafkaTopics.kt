package app.matcha.platform.events

import org.apache.kafka.clients.admin.NewTopic
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.kafka.config.TopicBuilder
import org.springframework.kafka.core.KafkaAdmin

/** Creates every [Topic] at startup with the configured partitions, replicas and retention. */
@Configuration(proxyBeanMethods = false)
class KafkaTopics {
    /** One topic per [Topic]. */
    @Bean
    fun matchaTopics(properties: KafkaTopicProperties): KafkaAdmin.NewTopics {
        val topics = Topic.entries.map { topic -> newTopic(topic, properties) }

        // NOTE: NewTopics only takes a Java vararg; the copy happens once, at startup.
        @Suppress("SpreadOperator")
        val newTopics = KafkaAdmin.NewTopics(*topics.toTypedArray())
        return newTopics
    }

    private fun newTopic(
        topic: Topic,
        properties: KafkaTopicProperties,
    ): NewTopic {
        val builder =
            TopicBuilder
                .name(topic.address)
                .partitions(properties.partitions)
                .config("retention.ms", properties.retention.toMillis().toString())
        properties.replicas?.let(builder::replicas)
        return builder.build()
    }
}
