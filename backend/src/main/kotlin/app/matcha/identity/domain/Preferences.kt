package app.matcha.identity.domain

data class Preferences(
    val cravings: List<String> = emptyList(),
    val dietary: List<Dietary> = emptyList(),
    val priceLevels: List<Int> = emptyList(),
    val areNotificationsEnabled: Boolean = false,
    val isUsingLocation: Boolean = false,
)
