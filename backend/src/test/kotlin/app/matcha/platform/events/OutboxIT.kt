package app.matcha.platform.events

import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.context.ApplicationEventPublisher
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.support.TransactionTemplate
import org.testcontainers.DockerClientFactory
import org.testcontainers.kafka.KafkaContainer
import java.time.Duration
import java.time.YearMonth
import java.time.format.DateTimeFormatter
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
    @Autowired val records: KafkaRecords,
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

        val record = records.await(Topic.IDENTITY.address) { it.key() == userId.toString() }
        assertThat(String(record.headers().lastHeader("event_type").value())).isEqualTo("user.onboarded")
        assertThat(Contracts.validateEvent(record.value())).isEmpty()
        assertThat(record.value())
            .contains(""""id":"${event.meta.id}"""")
            .contains(""""actor_id":"$userId"""")
            .contains(""""aggregate":{"type":"user","id":"$userId"}""")
            .contains(""""payload":{"user_id":"$userId","is_guest":true,"home_area_id":"baixa"}""")

        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(countWhere("event_publication", event.meta.id)).isZero()
            assertThat(countWhere("event_publication_archive", event.meta.id)).isOne()
        }
    }

    @Test
    fun `an event from a rolled back transaction is never stored or sent`() {
        val userId = UUID.randomUUID()
        val event = TestUserOnboarded(userId, isGuest = false, homeAreaId = "alfama")
        assertThatThrownBy {
            tx.executeWithoutResult {
                events.publishEvent(event)
                throw RolledBack()
            }
        }.isInstanceOf(RolledBack::class.java)
        assertThat(countWhere("event_publication", event.meta.id)).isZero()
        assertThat(countWhere("event_publication_archive", event.meta.id)).isZero()

        // Records with one key keep their order, so anything sent for the rolled back event would come before this one.
        val committed = TestUserOnboarded(userId, isGuest = false, homeAreaId = "alfama")
        tx.executeWithoutResult { events.publishEvent(committed) }
        val sent = records.awaitUntil(Topic.IDENTITY.address) { it.value().contains(committed.meta.id.toString()) }
        assertThat(sent.filter { it.key() == userId.toString() }.map { it.value() })
            .singleElement()
            .asString()
            .contains(committed.meta.id.toString())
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

        val record = records.await(Topic.IDENTITY.address) { it.key() == userId.toString() }
        assertThat(record.value()).contains(""""id":"${event.meta.id}"""")
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(countWhere("event_publication_archive", event.meta.id)).isOne()
        }
    }

    @Test
    fun `retry runs on one instance at a time and holds its lock only for one transaction`() {
        val failed = CountingFailedPublications()
        val instance = Outbox(failed, jdbc, OutboxProperties(), transactionManager)

        instance.retryUnpublished()
        assertThat(failed.resubmissions).isOne()
        assertThat(jdbc.queryForObject("select count(*) from pg_locks where locktype = 'advisory'", Int::class.java)).isZero()

        dataSource.connection.use { other ->
            other.autoCommit = false
            other.createStatement().use { it.execute("select pg_advisory_xact_lock(7310001)") }
            instance.retryUnpublished()
            assertThat(failed.resubmissions).isOne()
            other.commit()
        }

        instance.retryUnpublished()
        assertThat(failed.resubmissions).isEqualTo(2)
    }

    @Test
    fun `archive maintenance keeps current partitions and drops old ones`() {
        jdbc.execute(
            "create table if not exists event_publication_archive_2020_01 partition of event_publication_archive " +
                "for values from ('2020-01-01') to ('2020-02-01')",
        )
        val dropped = jdbc.queryForObject("select outbox_maintain_archive(interval '30 days')", Int::class.java)

        assertThat(dropped).isOne()
        val thisMonth = YearMonth.parse(jdbc.queryForObject("select to_char(now(), 'YYYY-MM')", String::class.java))
        val kept = (-1L..2L).map { "event_publication_archive_" + thisMonth.plusMonths(it).format(PARTITION_SUFFIX) }
        val partitions =
            jdbc.queryForList(
                "select child.relname from pg_inherits join pg_class parent on parent.oid = inhparent " +
                    "join pg_class child on child.oid = inhrelid where parent.relname = 'event_publication_archive'",
                String::class.java,
            )
        assertThat(partitions).containsExactlyInAnyOrderElementsOf(kept)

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

    private companion object {
        val PARTITION_SUFFIX: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy_MM")
    }

    private class RolledBack : RuntimeException("roll back")
}
