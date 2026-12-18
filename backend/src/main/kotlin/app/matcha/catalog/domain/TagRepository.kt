package app.matcha.catalog.domain

/** Reads the tags places can carry. */
interface TagRepository {
    fun tags(): List<Tag>

    fun tagsBySlug(slugs: Collection<String>): List<Tag>
}
