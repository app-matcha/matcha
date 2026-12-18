package app.matcha.interactions

import java.util.UUID

/** Records the swipes a person makes on deck cards. */
interface SwipeRecorder {
    /** Records [inputs] for [userId], skipping swipes already recorded and restaurants that do not exist. */
    fun record(
        userId: UUID,
        inputs: List<SwipeInput>,
    ): RecordedSwipes
}
