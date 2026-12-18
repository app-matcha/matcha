package app.matcha.lists.api

import app.matcha.lists.application.AdminListRow
import app.matcha.lists.application.AdminListSaved
import app.matcha.lists.application.AdminListView
import app.matcha.lists.application.ListAdmin
import app.matcha.lists.application.ListFile
import app.matcha.lists.application.ListFilePlace
import app.matcha.platform.web.BadRequestException
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import java.time.LocalDate

data class AdminListPlaceInput(
    val restaurant: String? = null,
    val placeId: String? = null,
    val name: String? = null,
    val tag: String? = null,
    val layout: String? = null,
    val blurb: String? = null,
    val order: String? = null,
    val photos: List<Int> = emptyList(),
)

/** A list as its YAML file writes it; dates are days in Lisbon, as in the file. */
data class AdminListInput(
    val slug: String? = null,
    val city: String? = null,
    val kind: String? = null,
    val status: String? = null,
    val checked: String? = null,
    val title: String? = null,
    val lede: String? = null,
    val closing: String? = null,
    val cover: String? = null,
    val startsAt: String? = null,
    val endsAt: String? = null,
    val badge: String? = null,
    val featured: Boolean = false,
    val position: Int = 0,
    val places: List<AdminListPlaceInput> = emptyList(),
)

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
    ) = admin.delete(slug)

    private fun AdminListInput.toFile() =
        ListFile(
            slug = slug,
            city = city,
            kind = kind,
            status = status,
            checked = checked.blankToNull()?.let { date("checked", it) },
            title = title,
            lede = lede,
            closing = closing,
            cover = cover.blankToNull(),
            startsAt = startsAt.blankToNull()?.let { ListYaml.instant(it, endOfDay = false) ?: invalid("starts_at") },
            endsAt = endsAt.blankToNull()?.let { ListYaml.instant(it, endOfDay = true) ?: invalid("ends_at") },
            badge = badge,
            featured = featured,
            position = position,
            places =
                places.map {
                    ListFilePlace(
                        restaurant = it.restaurant,
                        placeId = it.placeId.blankToNull(),
                        name = it.name,
                        tag = it.tag,
                        layout = it.layout,
                        blurb = it.blurb,
                        order = it.order,
                        photos = it.photos,
                    )
                },
        )

    private fun date(
        field: String,
        text: String,
    ): LocalDate = runCatching { LocalDate.parse(text) }.getOrNull() ?: invalid(field)

    private fun invalid(field: String): Nothing = throw BadRequestException("invalid_request", "$field must be a date such as 2026-12-31")

    private fun String?.blankToNull() = this?.trim()?.takeIf { it.isNotEmpty() }
}
