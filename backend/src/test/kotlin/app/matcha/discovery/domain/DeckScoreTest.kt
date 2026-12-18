package app.matcha.discovery.domain

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class DeckScoreTest {
    @Test
    fun `a good fit nearby beats a slightly better fit far away`() {
        assertThat(DeckScore.score(80, 300, true)).isGreaterThan(DeckScore.score(90, 3000, true))
    }

    @Test
    fun `an open place beats an equal one that is closed, and unknown hours are not held against a place`() {
        assertThat(DeckScore.score(70, 500, true)).isGreaterThan(DeckScore.score(70, 500, false))
        assertThat(DeckScore.score(70, 500, null)).isEqualTo(DeckScore.score(70, 500, true))
    }

    @Test
    fun `a strong fit that is closed still beats a weak fit that is open`() {
        assertThat(DeckScore.score(95, 200, false)).isGreaterThan(DeckScore.score(60, 200, true))
    }

    @Test
    fun `distance stops counting against a place beyond 4 km`() {
        assertThat(DeckScore.score(70, 4000, true)).isEqualTo(DeckScore.score(70, 9000, true))
    }

    @Test
    fun `without a known taste, the closest open place comes first`() {
        val closestOpen = DeckScore.score(null, 100, true)
        assertThat(closestOpen).isGreaterThan(DeckScore.score(null, 800, true)).isGreaterThan(DeckScore.score(null, 100, false))
    }
}
