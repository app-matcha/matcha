package app.matcha.catalog.domain

import app.matcha.catalog.RestaurantTraits
import java.time.Instant
import java.util.UUID

data class NewRestaurant(
    val id: UUID,
    val slug: String,
    val name: String,
    val source: String,
    val externalId: String,
)

data class DeckQuery(
    val areaId: String?,
    val near: GeoPoint?,
    val radiusM: Double?,
    val limit: Int,
    val excluded: Set<UUID>,
    val prices: Set<Int> = emptySet(),
    val dietary: Set<String> = emptySet(),
    val beyondArea: Boolean = false,
    val only: Set<UUID>? = null,
)

data class DeckEntry(
    val id: UUID,
    val distanceM: Int?,
    val awayM: Int?,
)

data class LocalHours(
    val hours: OpeningHours,
    val timezone: String?,
)

// NOTE: one repository owns all of the catalog module's tables, since no other module may touch them (AGENTS.md).
@Suppress("TooManyFunctions", "ComplexInterface")
interface CatalogRepository {
    fun upsertCity(city: City)

    fun upsertArea(area: AreaBoundary): Boolean

    fun assignMissingAreas(): Int

    fun areas(near: GeoPoint?): List<AreaSummary>

    fun tags(): List<Tag>

    fun deck(query: DeckQuery): List<DeckEntry>

    fun hours(ids: Collection<UUID>): Map<UUID, LocalHours>

    fun tagsBySlug(slugs: Collection<String>): List<Tag>

    fun findBySource(
        source: String,
        externalId: String,
    ): Restaurant?

    fun lock(id: UUID): Restaurant?

    fun idBySlug(slug: String): UUID?

    fun exists(id: UUID): Boolean

    fun traits(ids: Collection<UUID>): Map<UUID, RestaurantTraits>

    /** The hot or new mark of each of [ids] that has one. */
    fun highlights(ids: Collection<UUID>): Map<UUID, Highlight>

    /** Every place a curator marked as [kind]. */
    fun highlighted(kind: Highlight): Set<UUID>

    /** Live places whose name, cuisine or category contains [text], nearest to [near] first, else by name. */
    fun search(
        text: String,
        near: GeoPoint?,
        limit: Int,
    ): List<DeckEntry>

    /** Makes [highlights] the whole set of marked places. */
    fun replaceHighlights(highlights: Map<UUID, Highlight>)

    fun details(id: UUID): RestaurantDetails?

    /** Places in any status whose name or slug contains [text], newest change first, and how many there are. */
    fun browse(
        text: String?,
        status: RestaurantStatus?,
        limit: Int,
        offset: Int,
    ): Pair<Int, List<UUID>>

    /** Marks one place as hot or new, or clears its mark when [kind] is null. */
    fun setHighlight(
        id: UUID,
        kind: Highlight?,
    )

    /** The stored copy of the photo saved under [key], if it was copied from [sourceUrl]. */
    fun storedPhoto(
        key: String,
        sourceUrl: String,
    ): String?

    fun recordPhoto(
        key: String,
        sourceUrl: String,
        storedUrl: String,
    )

    fun slugTaken(slug: String): Boolean

    fun insert(restaurant: NewRestaurant)

    fun save(restaurant: Restaurant)

    fun assignArea(id: UUID): String?

    fun setStatus(
        id: UUID,
        status: RestaurantStatus,
        reason: String? = null,
    )

    fun replaceHours(
        id: UUID,
        hours: List<OpeningInterval>,
    )

    fun addTags(
        id: UUID,
        tagIds: Collection<UUID>,
    )

    fun replaceTags(
        id: UUID,
        tagIds: Collection<UUID>,
    )

    fun replacePhotos(
        id: UUID,
        urls: List<String>,
    )

    fun replaceMenuPhotos(
        id: UUID,
        urls: List<String>,
    )

    fun replaceDishes(
        id: UUID,
        dishes: List<Dish>,
    )

    fun recordChange(
        id: UUID,
        source: String,
        fields: List<String>,
    )

    fun markVerified(
        id: UUID,
        at: Instant,
        staleBefore: Instant,
    )

    fun flagUnverifiedSince(cutoff: Instant): Int
}
