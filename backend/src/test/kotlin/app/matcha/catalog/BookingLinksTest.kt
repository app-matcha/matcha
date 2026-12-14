package app.matcha.catalog

import app.matcha.catalog.domain.BookingLinks
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test

class BookingLinksTest {
    @Test
    fun `thefork restaurant pages are kept without tracking parameters`() {
        assertThat(BookingLinks.normalise(" https://www.TheFork.pt/restaurante/forno-rossio-r12345?cc=affiliate#menu "))
            .isEqualTo("https://www.thefork.pt/restaurante/forno-rossio-r12345")
        assertThat(BookingLinks.normalise("https://www.thefork.pt/restaurante/caf%C3%A9-lisboa-r987/"))
            .isEqualTo("https://www.thefork.pt/restaurante/caf%C3%A9-lisboa-r987")
    }

    @Test
    fun `other providers keep their query but not tracking parameters`() {
        assertThat(BookingLinks.normalise("https://bookings.zenchef.com/results?rid=123&utm_source=google"))
            .isEqualTo("https://bookings.zenchef.com/results?rid=123")
        assertThat(BookingLinks.normalise("https://www.solardospresuntos.com/#reservations"))
            .isEqualTo("https://www.solardospresuntos.com")
    }

    @Test
    fun `providers are named from the link host`() {
        assertThat(BookingLinks.provider("https://widget.thefork.com/abc")).isEqualTo("TheFork")
        assertThat(BookingLinks.provider("https://reservation.umai.io/x")).isEqualTo("UMAI")
        assertThat(BookingLinks.provider("https://www.sevenrooms.com/reservations/x")).isEqualTo("SevenRooms")
        assertThat(BookingLinks.provider("https://wa.me/351912345678")).isEqualTo("WhatsApp")
        assertThat(BookingLinks.provider("https://www.solardospresuntos.com")).isEqualTo("solardospresuntos.com")
        assertThat(BookingLinks.providerName("UMAI Restaurant Solutions")).isEqualTo("UMAI")
        assertThat(BookingLinks.providerName("CoverManager")).isEqualTo("CoverManager")
    }

    @Test
    fun `plain http, credentials, ports and non links are refused`() {
        listOf(
            "http://www.thefork.pt/restaurante/x-r1",
            "https://user@www.thefork.pt/restaurante/x-r1",
            "https://www.thefork.pt:8443/restaurante/x-r1",
            "javascript:alert(1)",
            "not a url",
        ).forEach { url ->
            assertThatThrownBy { BookingLinks.normalise(url) }.isInstanceOf(IllegalArgumentException::class.java)
        }
    }
}
