package app.matcha.catalog.domain

/** Where the catalog's photos live, under keys such as `google/<place id>-1`. */
interface PhotoStore {
    /**
     * Downloads [sourceUrl] and stores it under [key], returning the public URL, or null when the source is gone or is
     * not an image. Fails with [PhotoStorageUnavailableException] when photo storage is not set up.
     */
    fun copy(
        key: String,
        sourceUrl: String,
    ): String?

    /**
     * Stores [bytes] under [key] and returns the public URL. Fails with [PhotoStorageUnavailableException] when photo
     * storage is not set up.
     */
    fun upload(
        key: String,
        bytes: ByteArray,
        contentType: String,
    ): String
}
