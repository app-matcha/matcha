package app.matcha.support

import app.matcha.catalog.application.CuratedPhotos
import app.matcha.catalog.application.Curation
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantInfo
import app.matcha.ingestion.ScrapeRows
import app.matcha.ingestion.application.PlaceImport
import app.matcha.ingestion.domain.PlaceFormat
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import java.io.StringReader
import java.util.UUID

@Component
class TestRestaurants(
    private val import: PlaceImport,
    private val format: PlaceFormat,
    private val curation: Curation,
    private val photos: CuratedPhotos,
    private val jdbc: JdbcTemplate,
) {
    fun published(
        name: String,
        at: Pair<Double, Double> = ScrapeRows.BELEM_TOWER,
        tags: List<String> = emptyList(),
        price: Int = 2,
        hours: List<OpeningInterval> = (1..7).map { OpeningInterval(it, 720, 900) },
    ): UUID {
        val externalId = ScrapeRows.newId()
        import.run("google", "test", format.read(StringReader(ScrapeRows.csv(listOf(ScrapeRows.placeFormat(externalId, name, at))))))
        val id = jdbc.queryForObject("select id from catalog_restaurant where external_id = ?", UUID::class.java, externalId)!!
        curation.setInfo(id, RestaurantInfo("Avenida Brasília, 1400-038 Lisboa", "+351213620034", null, price))
        curation.setHours(id, hours)
        photos.setHeroPhoto(id, "https://photos.matcha.test/$id.jpg")
        if (tags.isNotEmpty()) curation.setTags(id, tags)
        curation.publish(id)
        return id
    }
}
