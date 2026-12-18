package app.matcha.interactions

import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.support.IntegrationTest
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import org.assertj.core.api.Assertions.assertThat
import org.awaitility.Awaitility.await
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.context.ApplicationEventPublisher
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.post
import org.springframework.transaction.support.TransactionTemplate
import java.time.Duration
import java.util.UUID

@IntegrationTest
class InteractionsCleanupIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val interactions: DeckExclusions,
    @Autowired val jdbc: JdbcTemplate,
    @Autowired val events: ApplicationEventPublisher,
    @Autowired val transactions: TransactionTemplate,
) {
    private val userId = UUID.randomUUID()

    private fun save(restaurantId: UUID) =
        mvc
            .post("/v1/swipes") {
                header("Authorization", "Bearer ${TestTokens.guest(userId)}")
                contentType = MediaType.APPLICATION_JSON
                content =
                    """{"swipes":[{"id":"${UUID.randomUUID()}","restaurant_id":"$restaurantId","action":"save",""" +
                    """"deck_id":"${UUID.randomUUID()}","position":0,"dwell_ms":1200,"client_ts":"2026-12-10T20:00:00Z"}]}"""
            }.andExpect { status { isOk() } }

    @Test
    fun `a guest's swipes and saves move to the account they join, and go when the account is deleted`() {
        val accountId = UUID.randomUUID()
        val place = restaurants.published("Carried Over")
        save(place)

        transactions.executeWithoutResult { events.publishEvent(UserMerged(accountId, fromUserId = userId)) }
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(interactions.hiddenFromDeck(userId)).isEmpty()
            assertThat(interactions.hiddenFromDeck(accountId)).containsExactly(place)
        }

        transactions.executeWithoutResult { events.publishEvent(UserDeleted(accountId)) }
        await().atMost(Duration.ofSeconds(10)).untilAsserted {
            assertThat(interactions.hiddenFromDeck(accountId)).isEmpty()
            assertThat(jdbc.queryForObject("select count(*) from interactions_swipe where user_id = ?", Int::class.java, accountId))
                .isZero()
        }
    }
}
