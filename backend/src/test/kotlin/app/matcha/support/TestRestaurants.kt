package app.matcha.support

import app.matcha.catalog.application.CuratedPhotos
import app.matcha.catalog.application.Curation
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.ingestion.ScrapeRows
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import java.util.UUID

@Component
class TestRestaurants(
    private val scrapes: TestScrapes,
    private val curation: Curation,
    private val photos: CuratedPhotos,
    private val jdbc: JdbcTemplate,
) {
    /** Imports a restaurant called [name] and publishes it. */
    fun published(
        name: String,
        at: Pair<Double, Double> = ScrapeRows.BELEM_TOWER,
        tags: List<String> = emptyList(),
        price: Int = 2,
        hours: List<OpeningInterval> = OPEN_AT_LUNCH,
    ): UUID {
        val externalId = ScrapeRows.newId()
        scrapes.import(listOf(ScrapeRows.placeFormat(id = externalId, title = name, at = at)))
        val id = jdbc.single<UUID>("select id from catalog_restaurant where external_id = ?", externalId)
        publish(id = id, tags = tags, price = price, hours = hours)
        return id
    }

    /** Gives an imported restaurant what publishing needs, then publishes it. */
    fun publish(
        id: UUID,
        tags: List<String> = emptyList(),
        price: Int = 2,
        hours: List<OpeningInterval> = OPEN_AT_LUNCH,
    ) {
        curation.setInfo(
            id,
            RestaurantInfo(address = "Avenida Brasília, 1400-038 Lisboa", phone = "+351213620034", website = null, priceLevel = price),
        )
        curation.setHours(id, hours)
        photos.setHeroPhoto(id, "https://photos.matcha.test/$id.jpg")
        if (tags.isNotEmpty()) curation.setTags(id, tags)
        curation.publish(id)
    }

    private companion object {
        val OPEN_AT_LUNCH = (1..7).map { OpeningInterval(weekday = it, opensMinute = 720, closesMinute = 900) }
    }
}
