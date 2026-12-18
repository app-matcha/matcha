package app.matcha.lists.domain

import java.time.Instant
import java.time.LocalDate
import java.util.UUID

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
    val isFeatured: Boolean,
    val position: Int,
    val checkedOn: LocalDate?,
    val issues: List<String>,
    val items: List<ListItem>,
)

/** Whether the list is live and inside its dates at [now]. */
fun CuratedList.isShownAt(now: Instant): Boolean =
    status == ListStatus.LIVE && (startsAt == null || !startsAt.isAfter(now)) && (endsAt == null || endsAt.isAfter(now))
