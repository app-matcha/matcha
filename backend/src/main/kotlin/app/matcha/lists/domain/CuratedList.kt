package app.matcha.lists.domain

import java.time.Instant
import java.time.LocalDate
import java.util.UUID

enum class ListKind(
    val value: String,
) {
    RANKED("ranked"),
    TAGGED("tagged"),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}

enum class ListStatus(
    val value: String,
) {
    DRAFT("draft"),
    LIVE("live"),
    ARCHIVED("archived"),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}

enum class ItemLayout(
    val value: String,
    /** How many photos the app needs to draw a place in this layout. */
    val photos: Int,
) {
    LEAD("lead", 1),
    INSET("inset", 1),
    PAIR("pair", 2),
    ;

    companion object {
        fun fromValue(value: String?) = entries.firstOrNull { it.value == value }
    }
}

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

data class ListItem(
    val position: Int,
    val restaurantId: UUID?,
    /** The restaurant's slug as the list file names it. */
    val restaurantRef: String,
    val placeId: String?,
    val name: String,
    val tag: String?,
    val blurb: String,
    val orderLine: String?,
    val layout: ItemLayout,
    val photos: List<Int>,
)

data class CuratedList(
    val id: UUID,
    val slug: String,
    val cityId: String,
    val kind: ListKind,
    val status: ListStatus,
    val title: String,
    val lede: String?,
    val closing: String?,
    val cover: PhotoRef?,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badgeSlug: String?,
    val featured: Boolean,
    val position: Int,
    val checkedOn: LocalDate?,
    val issues: List<String>,
    val items: List<ListItem>,
) {
    fun isShownAt(now: Instant) =
        status == ListStatus.LIVE && (startsAt == null || !startsAt.isAfter(now)) && (endsAt == null || endsAt.isAfter(now))
}
