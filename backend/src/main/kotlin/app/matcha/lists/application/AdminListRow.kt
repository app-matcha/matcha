package app.matcha.lists.application

import com.fasterxml.jackson.annotation.JsonProperty
import java.time.LocalDate

data class AdminListRow(
    val slug: String,
    val city: String,
    val kind: String,
    val status: String,
    val title: String,
    @get:JsonProperty("featured") val isFeatured: Boolean,
    val position: Int,
    val placeCount: Int,
    val startsAt: LocalDate?,
    val endsAt: LocalDate?,
    val badge: String?,
    val issues: List<String>,
    val coverPhotoUrl: String?,
)
