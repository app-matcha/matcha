package app.matcha.platform.events

import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import org.apache.kafka.clients.consumer.ConsumerConfig
import org.apache.kafka.clients.consumer.KafkaConsumer
import org.apache.kafka.common.TopicPartition
import org.apache.kafka.common.serialization.StringDeserializer
import org.assertj.core.api.Assertions.assertThat
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.kafka.autoconfigure.KafkaConnectionDetails
import org.springframework.context.ApplicationEventPublisher
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.transaction.support.TransactionTemplate
import java.time.Duration
import java.util.UUID

/** Test-only event; types starting with "test." are exempt from the AsyncAPI check. */
@EventType(name = "test.probe", topic = Topic.IDENTITY)
data class ProbeRecorded(
    val userId: UUID,
    val score: Int,
    override val meta: EventMeta = EventMeta(actorId = userId),
) : DomainEvent {
    override fun aggregate() = AggregateRef("user", userId.toString())

    override fun messageKey() = userId.toString()
}

@IntegrationTest
class OutboxIT(
    @Autowired val events: ApplicationEventPublisher,
    @Autowired val tx: TransactionTemplate,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val kafka: KafkaConnectionDetails,
) {
    @Test
    fun `an event committed with its state change reaches Kafka in the shared envelope`() {
        val userId = UUID.randomUUID()
        val event = ProbeRecorded(userId, score = 7)
        tx.executeWithoutResult { events.publishEvent(event) }

        val record =
            consume(Topic.IDENTITY.address) { it.key() == userId.toString() }
        assertThat(String(record.headers().lastHeader("event_type").value())).isEqualTo("test.probe")
        assertThat(Contracts.validateAsyncApi("/components/schemas/Envelope", record.value())).isEmpty()
        assertThat(record.value())
            .contains("\"id\":\"${event.meta.id}\"")
            .contains("\"type\":\"test.probe\"")
            .contains("\"actor_id\":\"$userId\"")
            .contains("\"aggregate\":{\"type\":\"user\",\"id\":\"$userId\"}")
            .contains("\"payload\":{\"user_id\":\"$userId\",\"score\":7}")

        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(countWhere("event_publication", event.meta.id)).isZero()
            assertThat(countWhere("event_publication_archive", event.meta.id)).isOne()
        }
    }

    @Test
    fun `an event from a rolled back transaction is never stored or sent`() {
        val event = ProbeRecorded(UUID.randomUUID(), score = 1)
        runCatching {
            tx.executeWithoutResult {
                events.publishEvent(event)
                error("roll back")
            }
        }
        Thread.sleep(1000)
        assertThat(countWhere("event_publication", event.meta.id)).isZero()
        assertThat(countWhere("event_publication_archive", event.meta.id)).isZero()
    }

    @Test
    fun `archive maintenance keeps current partitions and drops old ones`() {
        jdbc.execute(
            "create table if not exists event_publication_archive_2020_01 partition of event_publication_archive " +
                "for values from ('2020-01-01') to ('2020-02-01')",
        )
        val dropped = jdbc.queryForObject("select outbox_maintain_archive(interval '30 days')", Int::class.java)

        assertThat(dropped).isGreaterThanOrEqualTo(1)
        val partitions =
            jdbc.queryForList(
                "select child.relname from pg_inherits join pg_class parent on parent.oid = inhparent " +
                    "join pg_class child on child.oid = inhrelid where parent.relname = 'event_publication_archive'",
                String::class.java,
            )
        assertThat(partitions).doesNotContain("event_publication_archive_2020_01").hasSizeGreaterThanOrEqualTo(3)

        // Closed to Supabase's Data API roles, partitions included.
        val withoutRls =
            jdbc.queryForList(
                "select relname from pg_class where relname like 'event_publication%' and relkind in ('r', 'p') and not relrowsecurity",
                String::class.java,
            )
        assertThat(withoutRls).isEmpty()
    }

    private fun countWhere(
        table: String,
        eventId: UUID,
    ) = jdbc.queryForObject(
        "select count(*) from $table where serialized_event like ?",
        Int::class.java,
        "%$eventId%",
    )

    private fun consume(
        topic: String,
        match: (org.apache.kafka.clients.consumer.ConsumerRecord<String, String>) -> Boolean,
    ): org.apache.kafka.clients.consumer.ConsumerRecord<String, String> {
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
            val deadline = System.nanoTime() + Duration.ofSeconds(30).toNanos()
            while (System.nanoTime() < deadline) {
                consumer.poll(Duration.ofMillis(500)).firstOrNull(match)?.let { return it }
            }
        }
        error("No matching record on $topic within 30 s")
    }
}
