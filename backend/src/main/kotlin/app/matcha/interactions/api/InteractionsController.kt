package app.matcha.interactions.api

import app.matcha.catalog.RestaurantCard
import app.matcha.interactions.application.InteractionsService
import app.matcha.interactions.application.SwipeBatchView
import app.matcha.interactions.application.SwipeInput
import app.matcha.platform.security.CurrentUser
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import java.util.UUID

data class SwipeBatchRequest(
    val swipes: List<SwipeInput>,
)

@RestController
class InteractionsController(
    private val interactions: InteractionsService,
) {
    @PostMapping("/v1/swipes")
    fun swipes(
        user: CurrentUser,
        @RequestBody request: SwipeBatchRequest,
    ): SwipeBatchView = interactions.record(user.id, request.swipes)

    @DeleteMapping("/v1/swipes/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun undo(
        user: CurrentUser,
        @PathVariable id: UUID,
    ) = interactions.undo(user.id, id)

    @PostMapping("/v1/recommendations/{restaurantId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun reject(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) = interactions.reject(user.id, restaurantId)

    @GetMapping("/v1/me/saved")
    fun saved(user: CurrentUser): List<RestaurantCard> = interactions.saved(user.id)

    @PutMapping("/v1/me/saved/{restaurantId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun save(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) = interactions.save(user.id, restaurantId)

    @DeleteMapping("/v1/me/saved/{restaurantId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun unsave(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) = interactions.unsave(user.id, restaurantId)
}
