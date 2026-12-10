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
    fun `other sites, plain http and bare home pages are refused`() {
        listOf(
            "http://www.thefork.pt/restaurante/x-r1",
            "https://www.thefork.pt/",
            "https://www.thefork.pt",
            "https://www.thefork.pt/login",
            "https://www.thefork.co.uk/restaurant/x-r1",
            "https://thefork.pt.evil.example/restaurante/x-r1",
            "https://evil-thefork.pt/restaurante/x-r1",
            "https://user@www.thefork.pt/restaurante/x-r1",
            "https://www.thefork.pt:8443/restaurante/x-r1",
            "javascript:alert(1)",
            "not a url",
        ).forEach { url ->
            assertThatThrownBy { BookingLinks.normalise(url) }.isInstanceOf(IllegalArgumentException::class.java)
        }
    }
}
