package app.matcha.discovery.domain

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class DeckScoreTest {
    @Test
    fun `a good fit nearby beats a slightly better fit far away`() {
        assertThat(
            DeckScore.score(tasteFit = 80, distanceM = 300, isOpenNow = true),
        ).isGreaterThan(DeckScore.score(tasteFit = 90, distanceM = 3000, isOpenNow = true))
    }

    @Test
    fun `an open place beats an equal one that is closed, and unknown hours are not held against a place`() {
        assertThat(
            DeckScore.score(tasteFit = 70, distanceM = 500, isOpenNow = true),
        ).isGreaterThan(DeckScore.score(tasteFit = 70, distanceM = 500, isOpenNow = false))
        assertThat(
            DeckScore.score(tasteFit = 70, distanceM = 500, isOpenNow = null),
        ).isEqualTo(DeckScore.score(tasteFit = 70, distanceM = 500, isOpenNow = true))
    }

    @Test
    fun `a strong fit that is closed still beats a weak fit that is open`() {
        assertThat(
            DeckScore.score(tasteFit = 95, distanceM = 200, isOpenNow = false),
        ).isGreaterThan(DeckScore.score(tasteFit = 60, distanceM = 200, isOpenNow = true))
    }

    @Test
    fun `distance stops counting against a place beyond 4 km`() {
        assertThat(
            DeckScore.score(tasteFit = 70, distanceM = 4000, isOpenNow = true),
        ).isEqualTo(DeckScore.score(tasteFit = 70, distanceM = 9000, isOpenNow = true))
    }

    @Test
    fun `without a known taste, the closest open place comes first`() {
        val closestOpen = DeckScore.score(null, 100, true)
        assertThat(closestOpen).isGreaterThan(DeckScore.score(null, 800, true)).isGreaterThan(DeckScore.score(null, 100, false))
    }
}
