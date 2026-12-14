package app.matcha.discovery.domain

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class DeckScoreTest {
    @Test
    fun `a good fit nearby beats a slightly better fit far away`() {
        assertThat(DeckScore.of(80, 300, true)).isGreaterThan(DeckScore.of(90, 3000, true))
    }

    @Test
    fun `an open place beats an equal one that is closed, and unknown hours are not held against a place`() {
        assertThat(DeckScore.of(70, 500, true)).isGreaterThan(DeckScore.of(70, 500, false))
        assertThat(DeckScore.of(70, 500, null)).isEqualTo(DeckScore.of(70, 500, true))
    }

    @Test
    fun `a strong fit that is closed still beats a weak fit that is open`() {
        assertThat(DeckScore.of(95, 200, false)).isGreaterThan(DeckScore.of(60, 200, true))
    }

    @Test
    fun `distance stops counting against a place beyond 4 km`() {
        assertThat(DeckScore.of(70, 4000, true)).isEqualTo(DeckScore.of(70, 9000, true))
    }

    @Test
    fun `without a known taste, the closest open place comes first`() {
        val closestOpen = DeckScore.of(null, 100, true)
        assertThat(closestOpen).isGreaterThan(DeckScore.of(null, 800, true)).isGreaterThan(DeckScore.of(null, 100, false))
    }
}
