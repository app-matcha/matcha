package app.matcha.discovery.api

import app.matcha.interactions.SwipeInput

/** The body of `POST /v1/swipes`. */
data class SwipeBatchRequest(
    val swipes: List<SwipeInput>,
)
