package app.matcha.catalog.api

import app.matcha.catalog.application.AdminRestaurantInput
import app.matcha.catalog.application.AdminRestaurantPage
import app.matcha.catalog.application.AdminRestaurantView
import app.matcha.catalog.application.CatalogAdmin
import app.matcha.catalog.application.NewPlaceInput
import app.matcha.platform.web.Problems
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ProblemDetail
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.multipart.MultipartFile
import java.util.UUID

data class CloseInput(
    val reason: String? = null,
)

data class UploadedPhoto(
    val url: String,
)

/** The admin page's endpoints for places. Only admins reach /v1/admin (see AdminAccess). */
@RestController
class AdminCatalogController(
    private val admin: CatalogAdmin,
) {
    @GetMapping("/v1/admin/restaurants")
    fun restaurants(
        @RequestParam(required = false) q: String?,
        @RequestParam(required = false) status: String?,
        @RequestParam(defaultValue = "50") limit: Int,
        @RequestParam(defaultValue = "0") offset: Int,
    ): AdminRestaurantPage = admin.browse(q, status, limit, offset)

    @PostMapping("/v1/admin/restaurants")
    @ResponseStatus(HttpStatus.CREATED)
    fun create(
        @RequestBody input: NewPlaceInput,
    ): AdminRestaurantView = admin.create(input)

    @GetMapping("/v1/admin/restaurants/{id}")
    fun restaurant(
        @PathVariable id: UUID,
    ): AdminRestaurantView = admin.restaurant(id)

    @PutMapping("/v1/admin/restaurants/{id}")
    fun update(
        @PathVariable id: UUID,
        @RequestBody input: AdminRestaurantInput,
    ): AdminRestaurantView = admin.update(id, input)

    @PostMapping("/v1/admin/restaurants/{id}/publish")
    fun publish(
        @PathVariable id: UUID,
    ): AdminRestaurantView = admin.publish(id)

    @PostMapping("/v1/admin/restaurants/{id}/pause")
    fun pause(
        @PathVariable id: UUID,
    ): AdminRestaurantView = admin.pause(id)

    @PostMapping("/v1/admin/restaurants/{id}/close")
    fun close(
        @PathVariable id: UUID,
        @RequestBody(required = false) input: CloseInput?,
    ): AdminRestaurantView = admin.close(id, input?.reason)

    @PostMapping("/v1/admin/photos", consumes = [MediaType.MULTIPART_FORM_DATA_VALUE])
    @ResponseStatus(HttpStatus.CREATED)
    fun upload(
        @RequestPart("file") file: MultipartFile,
        @RequestParam(name = "restaurant_id", required = false) restaurantId: UUID?,
    ): UploadedPhoto = UploadedPhoto(admin.upload(restaurantId, file.bytes, file.contentType))

    @ExceptionHandler(IllegalArgumentException::class)
    fun invalid(e: IllegalArgumentException): ProblemDetail = Problems.problem(HttpStatus.BAD_REQUEST, "invalid_request", e.message)
}
