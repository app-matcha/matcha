package app.matcha.catalog.application

import app.matcha.catalog.CuratorPlace
import app.matcha.catalog.RestaurantPhotos
import app.matcha.catalog.domain.RestaurantFinder
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

@Service
@Transactional(readOnly = true)
class CuratorPlaces(
    private val finder: RestaurantFinder,
) : RestaurantPhotos {
    override fun curatorPlaces(ids: Collection<UUID>): Map<UUID, CuratorPlace> =
        ids
            .distinct()
            .mapNotNull { id ->
                finder.details(id)?.let { details ->
                    val r = details.restaurant
                    id to
                        CuratorPlace(
                            id = r.id,
                            slug = r.slug,
                            name = r.name,
                            status = r.status.value,
                            photoUrls = listOfNotNull(r.heroPhotoUrl) + details.photoUrls,
                        )
                }
            }.toMap()
}
