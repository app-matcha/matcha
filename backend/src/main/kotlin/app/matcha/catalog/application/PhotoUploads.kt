package app.matcha.catalog.application

import app.matcha.catalog.domain.PhotoStorageUnavailableException
import app.matcha.catalog.domain.PhotoStore
import app.matcha.catalog.domain.RestaurantFinder
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.errors.NotFoundException
import app.matcha.platform.errors.requireValidRequest
import org.springframework.stereotype.Service
import java.util.UUID

/**
 * Stores photos curators upload. Not transactional: the upload to storage can take seconds, and must not hold a
 * database connection while it does.
 */
@Service
class PhotoUploads(
    private val finder: RestaurantFinder,
    private val photos: PhotoStore,
) {
    /** Stores a photo a curator uploaded and returns its URL, to put on a place, a dish or a menu. */
    fun upload(
        restaurantId: UUID?,
        bytes: ByteArray,
        contentType: String?,
    ): String {
        val type = contentType?.substringBefore(';')?.trim()?.lowercase()
        requireValidRequest(bytes.isNotEmpty()) { "The photo is empty" }
        if (type == null || type !in PHOTO_TYPES) throw InvalidRequestException("Photos must be JPEG, PNG, WebP or HEIC")
        if (restaurantId != null && !finder.exists(restaurantId)) throw NotFoundException("No such restaurant")
        val key = "curated/${restaurantId ?: "shared"}/${UUID.randomUUID()}"
        return try {
            photos.upload(key, bytes, type)
        } catch (e: PhotoStorageUnavailableException) {
            throw InvalidRequestException(e.message.orEmpty(), "photo_storage_unavailable")
        }
    }

    private companion object {
        val PHOTO_TYPES = setOf("image/jpeg", "image/png", "image/webp", "image/heic")
    }
}
