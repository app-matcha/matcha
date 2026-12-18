package app.matcha.platform.events

import org.slf4j.LoggerFactory
import org.springframework.boot.context.event.ApplicationReadyEvent
import org.springframework.context.event.EventListener
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.modulith.events.FailedEventPublications
import org.springframework.modulith.events.ResubmissionOptions
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Component
import org.springframework.transaction.PlatformTransactionManager
import org.springframework.transaction.TransactionDefinition
import org.springframework.transaction.support.TransactionTemplate
import java.time.Duration

/** Retries events that failed to reach Kafka, and keeps the archive of sent events trimmed. */
@Component
class Outbox(
    private val failed: FailedEventPublications,
    private val jdbc: JdbcTemplate,
    private val properties: OutboxProperties,
    transactionManager: PlatformTransactionManager,
) {
    private val lockTransaction = TransactionTemplate(transactionManager)
    private val outsideTransaction =
        TransactionTemplate(transactionManager).apply {
            propagationBehavior = TransactionDefinition.PROPAGATION_NOT_SUPPORTED
        }

    private val log = LoggerFactory.getLogger(javaClass)

    /** Resubmits failed events old enough to retry, on one instance at a time. */
    @Scheduled(fixedDelayString = "\${matcha.outbox.retry-every:PT15S}", initialDelayString = "\${matcha.outbox.retry-every:PT15S}")
    fun retryUnpublished() {
        onOneInstance(RETRY_LOCK) { resubmit(properties.retryAfter) }
    }

    /** Resubmits failed events at least [minAge] old. */
    fun resubmit(minAge: Duration) {
        failed.resubmit(
            ResubmissionOptions
                .defaults()
                .withBatchSize(properties.batchSize)
                .withMaxInFlight(properties.batchSize)
                .withMinAge(minAge),
        )
    }

    private fun onOneInstance(
        lock: Long,
        work: () -> Unit,
    ) {
        lockTransaction.executeWithoutResult {
            val isAcquired = jdbc.queryForObject("select pg_try_advisory_xact_lock(?)", Boolean::class.java, lock) == true
            if (isAcquired) outsideTransaction.executeWithoutResult { work() }
        }
    }

    /** Makes the coming archive partitions and drops those past retention. */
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

    private companion object {
        const val RETRY_LOCK = 7_310_001L
    }
}
