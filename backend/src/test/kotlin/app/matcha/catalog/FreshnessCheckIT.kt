package app.matcha.catalog

import app.matcha.catalog.application.FreshnessCheck
import app.matcha.ingestion.ScrapeRows
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestScrapes
import app.matcha.support.single
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import java.time.Instant
import java.util.UUID

@IntegrationTest
class FreshnessCheckIT(
    @Autowired val scrapes: TestScrapes,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val freshness: FreshnessCheck,
    @Autowired val jdbc: JdbcTemplate,
) {
    private fun restaurantId(externalId: String): UUID =
        jdbc.single<UUID>("select id from catalog_restaurant where external_id = ?", externalId)

    @Test
    fun `a live restaurant not verified for 30 days is flagged for review`() {
        val stale = ScrapeRows.newId()
        val fresh = ScrapeRows.newId()
        scrapes.import(
            listOf(
                ScrapeRows.placeFormat(id = stale, title = "Velho", scrapedAt = "2026-01-05T11:00:00.000Z"),
                ScrapeRows.placeFormat(id = fresh, title = "Novo", scrapedAt = Instant.now().toString()),
            ),
        )
        val staleId = restaurantId(stale)
        val freshId = restaurantId(fresh)
        restaurants.publish(staleId)
        restaurants.publish(freshId)

        freshness.flagUnverified()

        val flagged =
            jdbc.queryForList(
                "select id from catalog_restaurant where review_due and id in (?, ?)",
                UUID::class.java,
                staleId,
                freshId,
            )
        assertThat(flagged).containsExactly(staleId)
    }
}
