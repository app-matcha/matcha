package app.matcha.lists.api

import app.matcha.lists.application.AdminListRow
import app.matcha.lists.application.AdminListSaved
import app.matcha.lists.application.AdminListView
import app.matcha.lists.application.ListAdmin
import app.matcha.lists.application.ListFile
import app.matcha.lists.application.ListFilePlace
import app.matcha.platform.errors.InvalidRequestException
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import java.time.LocalDate

/** The admin page's endpoints for curated lists. Only admins reach /v1/admin (see AdminAccess). */
@RestController
class AdminListsController(
    private val admin: ListAdmin,
) {
    @GetMapping("/v1/admin/lists")
    fun lists(): List<AdminListRow> = admin.all()

    @GetMapping("/v1/admin/lists/{slug}")
    fun list(
        @PathVariable slug: String,
    ): AdminListView = admin.list(slug)

    @PutMapping("/v1/admin/lists/{slug}")
    fun save(
        @PathVariable slug: String,
        @RequestBody input: AdminListInput,
    ): AdminListSaved = admin.save(slug, input.toFile())

    @DeleteMapping("/v1/admin/lists/{slug}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun delete(
        @PathVariable slug: String,
    ) {
        admin.delete(slug)
    }

    private fun AdminListInput.toFile() =
        ListFile(
            slug = slug,
            city = city,
            kind = kind,
            status = status,
            checked = checked.blankToNull()?.let { date(field = "checked", text = it) },
            title = title,
            lede = lede,
            closing = closing,
            cover = cover.blankToNull(),
            startsAt = startsAt.blankToNull()?.let { ListYaml.instant(it, endOfDay = false) ?: invalid("starts_at") },
            endsAt = endsAt.blankToNull()?.let { ListYaml.instant(it, endOfDay = true) ?: invalid("ends_at") },
            badge = badge,
            isFeatured = isFeatured,
            position = position,
            places =
                places.map { place ->
                    ListFilePlace(
                        restaurant = place.restaurant,
                        placeId = place.placeId.blankToNull(),
                        name = place.name,
                        tag = place.tag,
                        layout = place.layout,
                        blurb = place.blurb,
                        order = place.order,
                        photos = place.photos,
                    )
                },
        )

    private fun date(
        field: String,
        text: String,
    ): LocalDate = runCatching { LocalDate.parse(text) }.getOrNull() ?: invalid(field)

    private fun invalid(field: String): Nothing = throw InvalidRequestException("$field must be a date such as 2026-12-31")

    private fun String?.blankToNull() = this?.run { trim().takeIf { it.isNotEmpty() } }
}
