package app.matcha.lists.domain

/** A photo of a place, by its number: 1 is the hero photo, 2 and up the gallery in order. */
data class PhotoRef(
    val restaurantRef: String,
    val number: Int,
) {
    companion object {
        /** Reads `galeto/2`. */
        fun parse(text: String): PhotoRef? {
            val (ref, number) = text.split('/').takeIf { it.size == 2 } ?: return null
            return number.toIntOrNull()?.takeIf { it >= 1 && ref.isNotBlank() }?.let { PhotoRef(ref.trim(), it) }
        }
    }
}
