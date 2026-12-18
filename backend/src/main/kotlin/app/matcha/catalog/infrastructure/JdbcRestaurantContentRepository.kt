package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.Dish
import app.matcha.catalog.domain.OpeningInterval
import app.matcha.catalog.domain.RestaurantContentRepository
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Replaces a restaurant's hours, tags, photos, menu photos and dishes. */
@Repository
class JdbcRestaurantContentRepository(
    private val jdbc: JdbcClient,
) : RestaurantContentRepository {
    override fun replaceHours(
        id: UUID,
        hours: List<OpeningInterval>,
    ) {
        jdbc.sql("delete from catalog_opening_hours where restaurant_id = ?").param(id).update()
        hours.distinctBy { it.weekday to it.opensMinute }.forEach {
            jdbc
                .sql("insert into catalog_opening_hours (restaurant_id, weekday, opens_minute, closes_minute) values (?, ?, ?, ?)")
                .params(id, it.weekday, it.opensMinute, it.closesMinute)
                .update()
        }
    }

    override fun addTags(
        id: UUID,
        tagIds: Collection<UUID>,
    ) {
        tagIds.forEach {
            jdbc
                .sql("insert into catalog_restaurant_tag (restaurant_id, tag_id) values (?, ?) on conflict do nothing")
                .params(id, it)
                .update()
        }
    }

    override fun replaceTags(
        id: UUID,
        tagIds: Collection<UUID>,
    ) {
        jdbc.sql("delete from catalog_restaurant_tag where restaurant_id = ?").param(id).update()
        addTags(id, tagIds)
    }

    override fun replacePhotos(
        id: UUID,
        urls: List<String>,
    ) {
        jdbc.sql("delete from catalog_photo where restaurant_id = ?").param(id).update()
        urls.forEachIndexed { position, url ->
            jdbc
                .sql("insert into catalog_photo (restaurant_id, position, url) values (?, ?, ?)")
                .params(id, position, url)
                .update()
        }
    }

    override fun replaceMenuPhotos(
        id: UUID,
        urls: List<String>,
    ) {
        jdbc.sql("delete from catalog_menu_photo where restaurant_id = ?").param(id).update()
        urls.forEachIndexed { position, url ->
            jdbc
                .sql("insert into catalog_menu_photo (restaurant_id, position, url) values (?, ?, ?)")
                .params(id, position, url)
                .update()
        }
    }

    override fun replaceDishes(
        id: UUID,
        dishes: List<Dish>,
    ) {
        jdbc.sql("delete from catalog_dish where restaurant_id = ?").param(id).update()
        dishes.forEachIndexed { position, dish ->
            jdbc
                .sql("insert into catalog_dish (restaurant_id, position, name, price_cents, photo_url) values (?, ?, ?, ?, ?)")
                .params(listOf(id, position, dish.name, dish.priceCents, dish.photoUrl))
                .update()
        }
    }
}
