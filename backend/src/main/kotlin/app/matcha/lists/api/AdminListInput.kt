package app.matcha.lists.api

import com.fasterxml.jackson.annotation.JsonProperty

/** A list as its YAML file writes it; dates are days in Lisbon, as in the file. */
data class AdminListInput(
    val slug: String? = null,
    val city: String? = null,
    val kind: String? = null,
    val status: String? = null,
    val checked: String? = null,
    val title: String? = null,
    val lede: String? = null,
    val closing: String? = null,
    val cover: String? = null,
    val startsAt: String? = null,
    val endsAt: String? = null,
    val badge: String? = null,
    @param:JsonProperty("featured") val isFeatured: Boolean = false,
    val position: Int = 0,
    val places: List<AdminListPlaceInput> = emptyList(),
)
