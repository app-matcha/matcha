package app.matcha.discovery.api

import app.matcha.discovery.application.SwipeBatchView
import app.matcha.discovery.application.SwipeMatching
import app.matcha.platform.security.CurrentUser
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RestController

/** Swipes live in discovery because a like can make a match, and matching needs the person's taste. */
@RestController
class SwipeController(
    private val matching: SwipeMatching,
) {
    @PostMapping("/v1/swipes")
    fun swipes(
        user: CurrentUser,
        @RequestBody request: SwipeBatchRequest,
    ): SwipeBatchView = matching.record(user.id, request.swipes)
}
