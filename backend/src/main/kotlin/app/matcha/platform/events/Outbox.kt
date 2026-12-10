package app.matcha.platform.events

import org.slf4j.LoggerFactory
import org.springframework.boot.context.event.ApplicationReadyEvent
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.context.event.EventListener
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.modulith.events.IncompleteEventPublications
import org.springframework.modulith.events.ResubmissionOptions
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Component
import java.time.Duration

@ConfigurationProperties("matcha.outbox")
data class OutboxProperties(
    /** How long an unpublished event waits before the retry job sends it again. */
    val retryAfter: Duration = Duration.ofSeconds(30),
    /** Events per retry batch (ADR-0004: about 100, never more than 1,000). */
    val batchSize: Int = 100,
    /** How long published events are kept in the archive before their partition is dropped. */
    val retention: Duration = Duration.ofDays(30),
)

/**
 * Keeps the outbox small and fast (ADR-0004).
 *
 * Spring Modulith writes each event to `event_publication` in the business
 * transaction. With `completion-mode: archive` a published event moves to
 * `event_publication_archive`, so the hot table only ever holds unpublished
 * rows. The archive is partitioned by month and old partitions are dropped,
 * never deleted row by row.
 */
@Component
class Outbox(
    private val incomplete: IncompleteEventPublications,
    private val jdbc: JdbcTemplate,
    private val properties: OutboxProperties,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    /** Sends again events that Kafka did not acknowledge, for example during a broker outage. */
    @Scheduled(fixedDelayString = "\${matcha.outbox.retry-every:PT15S}", initialDelayString = "\${matcha.outbox.retry-every:PT15S}")
    fun retryUnpublished() {
        incomplete.resubmitIncompletePublications(
            ResubmissionOptions
                .defaults()
                .withBatchSize(properties.batchSize)
                .withMinAge(properties.retryAfter),
        )
    }

    @EventListener(ApplicationReadyEvent::class)
    @Scheduled(cron = "\${matcha.outbox.maintenance-cron:0 17 3 * * *}")
    fun maintainArchivePartitions() {
        val dropped =
            jdbc.queryForObject(
                "select outbox_maintain_archive(?::interval)",
                Int::class.java,
                "${properties.retention.toSeconds()} seconds",
            )
        if (dropped != null && dropped > 0) log.info("Dropped {} outbox archive partitions", dropped)
    }
}
