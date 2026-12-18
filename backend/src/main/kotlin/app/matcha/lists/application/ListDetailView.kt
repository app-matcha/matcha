package app.matcha.lists.application

import com.fasterxml.jackson.annotation.JsonProperty
import java.time.Instant

data class ListDetailView(
    val slug: String,
    val title: String,
    val lede: String?,
    val kind: String,
    val coverPhotoUrl: String?,
    @get:JsonProperty("featured") val isFeatured: Boolean,
    val placeCount: Int,
    val places: List<ListPlacePinView>,
    val startsAt: Instant?,
    val endsAt: Instant?,
    val badge: String?,
    val closing: String?,
    val items: List<ListItemView>,
    val keepReading: List<ListSummaryView>,
)
