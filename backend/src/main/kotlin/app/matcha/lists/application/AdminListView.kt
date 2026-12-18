package app.matcha.lists.application

import com.fasterxml.jackson.annotation.JsonProperty
import java.time.LocalDate

/** A list the way its YAML file writes it, plus what the catalog knows about each place. */
data class AdminListView(
    val slug: String,
    val city: String,
    val kind: String,
    val status: String,
    val checked: LocalDate?,
    val title: String,
    val lede: String?,
    val closing: String?,
    val cover: String?,
    /** Days in Lisbon, both included, as list files write them. */
    val startsAt: LocalDate?,
    val endsAt: LocalDate?,
    val badge: String?,
    @get:JsonProperty("featured") val isFeatured: Boolean,
    val position: Int,
    val issues: List<String>,
    val places: List<AdminListPlace>,
)
