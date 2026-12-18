package app.matcha.identity.application

import com.fasterxml.jackson.annotation.JsonProperty

data class PreferencesInput(
    val cravings: List<String>? = null,
    val dietary: List<String>? = null,
    val priceLevels: List<Int>? = null,
    @param:JsonProperty("notifications_enabled") val areNotificationsEnabled: Boolean? = null,
    @param:JsonProperty("use_location") val isUsingLocation: Boolean? = null,
)
