package app.matcha.catalog.application

import app.matcha.catalog.domain.AreaRepository
import app.matcha.catalog.domain.GeoPoint
import app.matcha.catalog.domain.TagRepository
import app.matcha.catalog.pointOf
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

/** The reference data the app filters by: areas and tags. */
@Service
@Transactional(readOnly = true)
class CatalogQueries(
    private val areas: AreaRepository,
    private val tags: TagRepository,
) {
    fun areas(
        lat: Double?,
        lng: Double?,
    ): List<AreaView> =
        areas.areas(pointOf(lat, lng)?.let { GeoPoint(lat = it.lat, lng = it.lng) }).map {
            AreaView(id = it.id, name = it.name, city = it.city, placeCount = it.placeCount, distanceM = it.distanceM)
        }

    fun tags(): List<TagView> = tags.tags().map { TagView(id = it.id, kind = it.kind.value, slug = it.slug, label = it.label) }
}
