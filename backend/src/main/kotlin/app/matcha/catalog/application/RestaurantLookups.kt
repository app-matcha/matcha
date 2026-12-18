package app.matcha.catalog.application

import app.matcha.catalog.PlaceSources
import app.matcha.catalog.RestaurantLookup
import app.matcha.catalog.domain.RestaurantFinder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

@Service
@Transactional(readOnly = true)
class RestaurantLookups(
    private val finder: RestaurantFinder,
) : RestaurantLookup {
    override fun byPlaceId(placeId: String): UUID? = finder.findBySource(source = PlaceSources.GOOGLE, externalId = placeId.trim())?.id

    override fun byReference(reference: String): UUID? {
        val key = reference.trim()
        return key.toUuidOrNull()?.takeIf(finder::exists) ?: byPlaceId(key) ?: finder.idBySlug(key)
    }

    private fun String.toUuidOrNull(): UUID? = if (UUID_TEXT.matches(this)) UUID.fromString(this) else null

    private companion object {
        val UUID_TEXT = Regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")
    }
}
