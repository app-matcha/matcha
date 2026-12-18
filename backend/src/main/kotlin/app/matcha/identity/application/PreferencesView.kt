package app.matcha.identity.application

import com.fasterxml.jackson.annotation.JsonProperty

data class PreferencesView(
    val cravings: List<String>,
    val dietary: List<String>,
    val priceLevels: List<Int>,
    @get:JsonProperty("notifications_enabled") val areNotificationsEnabled: Boolean,
    @get:JsonProperty("use_location") val isUsingLocation: Boolean,
)
