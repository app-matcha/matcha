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
    val retryAfter: Duration = Duration.ofSeconds(30),
    val batchSize: Int = 100,
    val retention: Duration = Duration.ofDays(30),
)

@Component
class Outbox(
    private val incomplete: IncompleteEventPublications,
    private val jdbc: JdbcTemplate,
    private val properties: OutboxProperties,
) {
    private val log = LoggerFactory.getLogger(javaClass)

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
