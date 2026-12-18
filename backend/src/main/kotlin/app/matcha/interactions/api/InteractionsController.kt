package app.matcha.interactions.api

import app.matcha.catalog.RestaurantCard
import app.matcha.interactions.application.SavedPlacesService
import app.matcha.interactions.application.SwipeService
import app.matcha.platform.security.CurrentUser
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import java.util.UUID

@RestController
class InteractionsController(
    private val swipes: SwipeService,
    private val saved: SavedPlacesService,
) {
    @DeleteMapping("/v1/swipes/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun undo(
        user: CurrentUser,
        @PathVariable id: UUID,
    ) {
        swipes.undo(userId = user.id, swipeId = id)
    }

    @PostMapping("/v1/recommendations/{restaurantId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun reject(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) {
        saved.reject(user.id, restaurantId)
    }

    @GetMapping("/v1/me/saved")
    fun saved(user: CurrentUser): List<RestaurantCard> = saved.saved(user.id)

    @PutMapping("/v1/me/saved/{restaurantId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun save(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) {
        saved.save(user.id, restaurantId)
    }

    @DeleteMapping("/v1/me/saved/{restaurantId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun unsave(
        user: CurrentUser,
        @PathVariable restaurantId: UUID,
    ) {
        saved.unsave(user.id, restaurantId)
    }
}
