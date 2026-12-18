package app.matcha.catalog.api

/** A row of the photos file: a fresh link to a place's photo, menu photo or dish photo. */
data class PlacePhoto(
    /** `photo`, `menu` or `dish`. */
    val kind: String,
    /** The dish's name, for a dish photo. */
    val name: String?,
    val url: String,
)
