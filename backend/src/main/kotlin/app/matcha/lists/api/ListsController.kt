package app.matcha.lists.api

import app.matcha.lists.application.ListDetailView
import app.matcha.lists.application.ListQueries
import app.matcha.lists.application.ListSummaryView
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.security.CurrentUser
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
class ListsController(
    private val queries: ListQueries,
) {
    @GetMapping("/v1/lists")
    fun lists(
        @RequestParam city: String,
    ): List<ListSummaryView> {
        if (!CITY.matches(city)) throw InvalidRequestException("city must be a city id, such as lisbon")
        return queries.lists(city)
    }

    @GetMapping("/v1/lists/{slug}")
    fun list(
        @PathVariable slug: String,
    ): ListDetailView = queries.list(slug)

    @PutMapping("/v1/lists/{slug}/saved")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun save(
        user: CurrentUser,
        @PathVariable slug: String,
    ) {
        queries.save(user.id, slug)
    }

    private companion object {
        val CITY = Regex("^[a-z0-9]+(-[a-z0-9]+)*$")
    }
}
