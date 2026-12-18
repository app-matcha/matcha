package app.matcha.discovery.api

import app.matcha.discovery.application.DeckService
import app.matcha.discovery.application.DeckView
import app.matcha.platform.security.CurrentUser
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

@RestController
class DeckController(
    private val decks: DeckService,
) {
    @GetMapping("/v1/deck")
    fun deck(
        user: CurrentUser,
        params: DeckParams,
    ): DeckView = decks.deck(user.id, params.toRequest())
}
