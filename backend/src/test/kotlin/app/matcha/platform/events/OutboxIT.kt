package app.matcha.platform.events

import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import org.apache.kafka.clients.consumer.ConsumerConfig
import org.apache.kafka.clients.consumer.ConsumerRecord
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
import org.springframework.modulith.events.IncompleteEventPublications
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.support.TransactionTemplate
import org.testcontainers.DockerClientFactory
import org.testcontainers.kafka.KafkaContainer
import java.lang.reflect.Proxy
import java.time.Duration
import java.util.UUID
import javax.sql.DataSource

@EventType(name = "user.onboarded", topic = Topic.IDENTITY)
data class TestUserOnboarded(
    val userId: UUID,
    val isGuest: Boolean,
    val homeAreaId: String,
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
    @Autowired val broker: KafkaContainer,
    @Autowired val outbox: Outbox,
    @Autowired val dataSource: DataSource,
    @Autowired val transactionManager: PlatformTransactionManager,
) {
    @Test
    fun `an event committed with its state change reaches Kafka in the shared envelope`() {
        val userId = UUID.randomUUID()
        val event = TestUserOnboarded(userId, isGuest = true, homeAreaId = "baixa")
        tx.executeWithoutResult { events.publishEvent(event) }

        val record = consume(Topic.IDENTITY.address) { it.key() == userId.toString() }
        assertThat(String(record.headers().lastHeader("event_type").value())).isEqualTo("user.onboarded")
        assertThat(Contracts.validateEvent(record.value())).isEmpty()
        assertThat(record.value())
            .contains("\"id\":\"${event.meta.id}\"")
            .contains("\"actor_id\":\"$userId\"")
            .contains("\"aggregate\":{\"type\":\"user\",\"id\":\"$userId\"}")
            .contains("\"payload\":{\"user_id\":\"$userId\",\"is_guest\":true,\"home_area_id\":\"baixa\"}")

        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(countWhere("event_publication", event.meta.id)).isZero()
            assertThat(countWhere("event_publication_archive", event.meta.id)).isOne()
        }
    }

    @Test
    fun `an event from a rolled back transaction is never stored or sent`() {
        val userId = UUID.randomUUID()
        val event = TestUserOnboarded(userId, isGuest = false, homeAreaId = "alfama")
        runCatching {
            tx.executeWithoutResult {
                events.publishEvent(event)
                error("roll back")
            }
        }
        assertThat(countWhere("event_publication", event.meta.id)).isZero()
        assertThat(countWhere("event_publication_archive", event.meta.id)).isZero()
        assertThat(findRecord(Topic.IDENTITY.address, Duration.ofSeconds(3)) { it.key() == userId.toString() }).isNull()
    }

    @Test
    fun `an event published while Kafka is down is kept and sent once Kafka is back`() {
        val userId = UUID.randomUUID()
        val event = TestUserOnboarded(userId, isGuest = true, homeAreaId = "graca")
        val docker = DockerClientFactory.instance().client()
        docker.pauseContainerCmd(broker.containerId).exec()
        try {
            tx.executeWithoutResult { events.publishEvent(event) }
            await().atMost(Duration.ofSeconds(30)).untilAsserted {
                assertThat(statusOf(event.meta.id)).isEqualTo("FAILED")
            }
            assertThat(countWhere("event_publication_archive", event.meta.id)).isZero()
        } finally {
            docker.unpauseContainerCmd(broker.containerId).exec()
        }

        outbox.resubmit(Duration.ZERO)

        val record = consume(Topic.IDENTITY.address) { it.key() == userId.toString() }
        assertThat(record.value()).contains("\"id\":\"${event.meta.id}\"")
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(countWhere("event_publication_archive", event.meta.id)).isOne()
        }
    }

    @Test
    fun `retry runs on one instance at a time and holds its lock only for one transaction`() {
        var retries = 0
        val incomplete =
            Proxy.newProxyInstance(javaClass.classLoader, arrayOf(IncompleteEventPublications::class.java)) { _, _, _ ->
                retries++
                null
            } as IncompleteEventPublications
        val instance = Outbox(incomplete, jdbc, OutboxProperties(), transactionManager)

        instance.retryUnpublished()
        assertThat(retries).isOne()
        assertThat(jdbc.queryForObject("select count(*) from pg_locks where locktype = 'advisory'", Int::class.java)).isZero()

        dataSource.connection.use { other ->
            other.autoCommit = false
            other.createStatement().use { it.execute("select pg_advisory_xact_lock(7310001)") }
            instance.retryUnpublished()
            assertThat(retries).isOne()
            other.commit()
        }

        instance.retryUnpublished()
        assertThat(retries).isEqualTo(2)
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

    private fun statusOf(eventId: UUID) =
        jdbc
            .queryForList(
                "select status from event_publication where serialized_event like ?",
                String::class.java,
                "%$eventId%",
            ).firstOrNull()

    private fun consume(
        topic: String,
        match: (ConsumerRecord<String, String>) -> Boolean,
    ): ConsumerRecord<String, String> =
        findRecord(topic, Duration.ofSeconds(30), match) ?: error("No matching record on $topic within 30 s")

    private fun findRecord(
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
}
