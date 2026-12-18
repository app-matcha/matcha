package app.matcha.lists.application

import java.time.Instant
import java.time.LocalDate

/** One list as its file in the dataset repo writes it. */
data class ListFile(
    val slug: String?,
    val city: String?,
    val kind: String?,
    val status: String?,
    val checked: LocalDate?,
    val title: String?,
    val lede: String?,
    val closing: String?,
    val cover: String?,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badge: String?,
    val isFeatured: Boolean,
    val position: Int,
    val places: List<ListFilePlace>,
    /** Fields the file has but that could not be read, such as a date that is not a date; the list is not imported. */
    val unreadable: List<String> = emptyList(),
)
