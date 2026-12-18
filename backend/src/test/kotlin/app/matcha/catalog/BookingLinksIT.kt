package app.matcha.catalog

import app.matcha.catalog.application.BookingLinkImport
import app.matcha.catalog.application.BookingLinkRow
import app.matcha.contracts.OpenApiContractIT
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import app.matcha.support.KafkaRecords
import app.matcha.support.TestRestaurants
import app.matcha.support.TestTokens
import app.matcha.support.single
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.get

@IntegrationTest
class BookingLinksIT(
    @Autowired val mvc: MockMvc,
    @Autowired val restaurants: TestRestaurants,
    @Autowired val bookingLinks: BookingLinkImport,
    @Autowired val records: KafkaRecords,
    @Autowired val jdbc: JdbcTemplate,
) {
    private val token = "Bearer ${TestTokens.guest()}"

    private fun ResultActionsDsl.matchesContract() = andExpect { match(openApi().isValid(OpenApiContractIT.validator)) }

    @Test
    fun `a TheFork link is served as the booking option and announced`() {
        val id = restaurants.published("Com Reserva")
        val slug = jdbc.single<String>("select slug from catalog_restaurant where id = ?", id)

        val report =
            bookingLinks.run(
                listOf(
                    BookingLinkRow(restaurant = slug, url = "https://www.thefork.pt/restaurante/com-reserva-r1?cc=x"),
                    BookingLinkRow(restaurant = "no-such-place", url = "https://www.thefork.pt/restaurante/x-r2"),
                    BookingLinkRow(restaurant = id.toString(), url = "http://example.com/book"),
                    BookingLinkRow(restaurant = id.toString(), url = " "),
                ),
            )
        assertThat(report.set).isOne
        assertThat(report.skippedBlank).isOne
        assertThat(report.unknownRestaurants).containsExactly("no-such-place")
        assertThat(report.invalid).containsExactly(id.toString())
        assertThat(
            bookingLinks
                .run(
                    listOf(BookingLinkRow(restaurant = id.toString(), url = "https://www.thefork.pt/restaurante/com-reserva-r1")),
                ).unchanged,
        ).isOne
        val event = records.awaitEvent(topic = Topic.CATALOG.address, key = id.toString(), type = "restaurant.updated")
        assertThat(Contracts.validateEvent(event)).isEmpty()
        assertThat(event).contains(""""changed":["booking"]""")

        mvc
            .get("/v1/restaurants/$id") { header("Authorization", token) }
            .andExpect {
                jsonPath("$.booking.provider") { value("TheFork") }
                jsonPath("$.booking.url") { value("https://www.thefork.pt/restaurante/com-reserva-r1") }
            }.matchesContract()

        assertThat(bookingLinks.run(listOf(BookingLinkRow(restaurant = slug, url = "remove"))).removed).isOne
        mvc
            .get("/v1/restaurants/$id") { header("Authorization", token) }
            .andExpect { jsonPath("$.booking") { doesNotExist() } }
            .matchesContract()
    }
}
