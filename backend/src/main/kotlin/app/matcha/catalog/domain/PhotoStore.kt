package app.matcha.catalog.domain

interface PhotoStore {
    fun copy(
        key: String,
        sourceUrl: String,
    ): String?
}
