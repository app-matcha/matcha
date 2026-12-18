package app.matcha.lists.domain

import java.util.UUID

interface ListRepository {
    fun idBySlug(slug: String): UUID?

    /** Inserts or replaces the list with this id, items included. */
    fun save(list: CuratedList)

    fun bySlug(slug: String): CuratedList?

    fun live(cityId: String): List<CuratedList>

    /** Every list in any status, for curators, with its items. */
    fun all(): List<CuratedList>

    fun delete(slug: String): Boolean
}
