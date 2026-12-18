package app.matcha.catalog.domain

interface PhotoStore {
    fun copy(
        key: String,
        sourceUrl: String,
    ): String?

    /** Stores [bytes] under [key] and returns the public URL, or null when photo storage is not set up. */
    fun upload(
        key: String,
        bytes: ByteArray,
        contentType: String,
    ): String?
}
