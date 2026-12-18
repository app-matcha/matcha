package app.matcha.catalog

import java.util.UUID

/** A place as a curator sees it, whatever its status, with its photos numbered as lists name them. */
data class CuratorPlace(
    /** The restaurant. */
    val id: UUID,
    /** The slug list files name it by. */
    val slug: String,
    /** Its name. */
    val name: String,
    /** Its status, such as `draft` or `live`. */
    val status: String,
    /** Photo 1 is the hero photo, 2 and up the gallery in order. */
    val photoUrls: List<String>,
)
