package app.matcha.catalog.infrastructure

import app.matcha.catalog.RestaurantTraits
import app.matcha.catalog.domain.NewRestaurant
import app.matcha.catalog.domain.Restaurant
import app.matcha.catalog.domain.RestaurantRepository
import app.matcha.catalog.domain.RestaurantStatus
import org.springframework.jdbc.core.simple.JdbcClient
import org.springframework.stereotype.Repository
import java.sql.ResultSet
import java.sql.Timestamp
import java.sql.Types
import java.time.Instant
import java.util.UUID

/** Writes and locks rows of catalog_restaurant. */
@Repository
class JdbcRestaurantRepository(
    private val jdbc: JdbcClient,
) : RestaurantRepository {
    override fun insert(restaurant: NewRestaurant) {
        jdbc
            .sql("insert into catalog_restaurant (id, slug, name, source, external_id) values (?, ?, ?, ?, ?)")
            .params(restaurant.id, restaurant.slug, restaurant.name, restaurant.source, restaurant.externalId)
            .update()
    }

    override fun save(restaurant: Restaurant) {
        jdbc
            .sql(
                """
                update catalog_restaurant
                set name = :name, address = :address, phone = :phone, website = :website,
                    location = case when cast(:lat as double precision) is null then null
                                    else ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography end,
                    price_level = :priceLevel, booking_url = :bookingUrl, booking_provider = :bookingProvider,
                    price_range = :priceRange, menu_url = :menuUrl, hero_photo_url = :heroPhotoUrl, updated_at = now()
                where id = :id
                """.trimIndent(),
            ).param("name", restaurant.name)
            .param("address", restaurant.address)
            .param("phone", restaurant.phone)
            .param("website", restaurant.website)
            .param("lat", restaurant.location?.lat, Types.DOUBLE)
            .param("lng", restaurant.location?.lng, Types.DOUBLE)
            .param("priceLevel", restaurant.priceLevel, Types.SMALLINT)
            .param("heroPhotoUrl", restaurant.heroPhotoUrl)
            .param("bookingUrl", restaurant.bookingUrl)
            .param("bookingProvider", restaurant.bookingProvider)
            .param("priceRange", restaurant.priceRange)
            .param("menuUrl", restaurant.menuUrl)
            .param("id", restaurant.id)
            .update()
    }

    override fun lock(id: UUID): Restaurant? =
        jdbc
            .sql("$SELECT_RESTAURANT where id = ? for update")
            .param(id)
            .query { rs, _ -> rs.toRestaurant() }
            .optional()
            .orElse(null)

    override fun lockBySource(
        source: String,
        externalId: String,
    ): Restaurant? =
        jdbc
            .sql("$SELECT_RESTAURANT where source = ? and external_id = ? for update")
            .params(source, externalId)
            .query { rs, _ -> rs.toRestaurant() }
            .optional()
            .orElse(null)

    override fun slugTaken(slug: String) =
        jdbc
            .sql("select exists (select 1 from catalog_restaurant where slug = ?)")
            .param(slug)
            .query(Boolean::class.java)
            .single()

    override fun setStatus(
        id: UUID,
        status: RestaurantStatus,
        reason: String?,
    ) {
        jdbc
            .sql(
                """
                update catalog_restaurant
                set status = :status, status_reason = :reason, updated_at = now(),
                    published_at = case when :status = 'live' then coalesce(published_at, now()) else published_at end
                where id = :id
                """.trimIndent(),
            ).param(STATUS, status.value)
            .param("reason", reason)
            .param("id", id)
            .update()
    }

    override fun assignArea(id: UUID): String? =
        jdbc
            .sql(
                """
                update catalog_restaurant r
                set area_id = (select a.id from catalog_area a where ST_Covers(a.boundary, r.location::geometry) order by a.id limit 1),
                    updated_at = now()
                where r.id = ?
                returning r.area_id
                """.trimIndent(),
            ).param(id)
            .query(String::class.java)
            .optional()
            .orElse(null)

    override fun recordChange(
        id: UUID,
        source: String,
        fields: List<String>,
    ) {
        jdbc
            .sql("insert into catalog_restaurant_change (restaurant_id, source, fields) values (?, ?, ?)")
            .params(id, source, fields.toTypedArray())
            .update()
    }

    override fun markVerified(
        id: UUID,
        at: Instant,
        staleBefore: Instant,
    ) {
        jdbc
            .sql(
                "update catalog_restaurant set verified_at = greatest(verified_at, :at), " +
                    "review_due = review_due and greatest(verified_at, :at) < :staleBefore where id = :id",
            ).param("at", Timestamp.from(at))
            .param("staleBefore", Timestamp.from(staleBefore))
            .param("id", id)
            .update()
    }

    override fun flagUnverifiedSince(cutoff: Instant): Int =
        jdbc
            .sql(
                "update catalog_restaurant set review_due = true " +
                    "where status = 'live' and not review_due and (verified_at is null or verified_at < ?)",
            ).param(Timestamp.from(cutoff))
            .update()
}
