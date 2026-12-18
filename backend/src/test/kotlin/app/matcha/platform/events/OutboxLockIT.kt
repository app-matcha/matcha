package app.matcha.platform.events

import app.matcha.support.IntegrationTest
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.transaction.PlatformTransactionManager
import javax.sql.DataSource

@IntegrationTest
class OutboxLockIT(
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val dataSource: DataSource,
    @Autowired val transactionManager: PlatformTransactionManager,
) {
    @Test
    fun `retry runs on one instance at a time and holds its lock only for one transaction`() {
        val failed = CountingFailedPublications()
        val instance = Outbox(failed = failed, jdbc = jdbc, properties = OutboxProperties(), transactionManager = transactionManager)

        instance.retryUnpublished()
        assertThat(failed.resubmissions).isOne()
        assertThat(jdbc.queryForObject("select count(*) from pg_locks where locktype = 'advisory'", Int::class.java)).isZero()

        dataSource.connection.use { other ->
            other.autoCommit = false
            other.createStatement().use { statement -> statement.execute("select pg_advisory_xact_lock(7310001)") }
            instance.retryUnpublished()
            assertThat(failed.resubmissions).isOne()
            other.commit()
        }

        instance.retryUnpublished()
        assertThat(failed.resubmissions).isEqualTo(2)
    }
}
