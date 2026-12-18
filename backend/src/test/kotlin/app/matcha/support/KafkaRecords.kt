package app.matcha.support

import org.apache.kafka.clients.consumer.ConsumerConfig
import org.apache.kafka.clients.consumer.ConsumerRecord
import org.apache.kafka.clients.consumer.KafkaConsumer
import org.apache.kafka.common.TopicPartition
import org.apache.kafka.common.serialization.StringDeserializer
import org.springframework.boot.kafka.autoconfigure.KafkaConnectionDetails
import org.springframework.stereotype.Component
import java.time.Duration

@Component
class KafkaRecords(
    private val kafka: KafkaConnectionDetails,
) {
    fun await(
        topic: String,
        match: (ConsumerRecord<String, String>) -> Boolean,
    ): ConsumerRecord<String, String> = find(topic, Duration.ofSeconds(30), match) ?: error("No matching record on $topic within 30 s")

    fun find(
        topic: String,
        within: Duration,
        match: (ConsumerRecord<String, String>) -> Boolean,
    ): ConsumerRecord<String, String>? {
        val props =
            mapOf(
                ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG to kafka.bootstrapServers.joinToString(","),
                ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG to false,
            )
        KafkaConsumer(props, StringDeserializer(), StringDeserializer()).use { consumer ->
            val partitions =
                consumer.partitionsFor(topic, Duration.ofSeconds(10)).map { TopicPartition(it.topic(), it.partition()) }
            consumer.assign(partitions)
            consumer.seekToBeginning(partitions)
            val deadline = System.nanoTime() + within.toNanos()
            while (System.nanoTime() < deadline) {
                consumer.poll(Duration.ofMillis(500)).firstOrNull(match)?.let { return it }
            }
        }
        return null
    }

    /** Every record on [topic] up to and including the first that matches [last]; fails if none does within 30 s. */
    fun awaitUntil(
        topic: String,
        last: (ConsumerRecord<String, String>) -> Boolean,
    ): List<ConsumerRecord<String, String>> {
        val seen = mutableListOf<ConsumerRecord<String, String>>()
        await(topic) { record ->
            seen += record
            last(record)
        }
        return seen
    }

    fun awaitEvent(
        topic: String,
        key: String,
        type: String,
    ): String = await(topic) { it.key() == key && it.value().contains(""""type":"$type"""") }.value()
}
