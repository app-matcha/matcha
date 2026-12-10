package app.matcha.identity.domain

import java.time.Instant
import java.time.LocalDate
import java.util.UUID

data class Profile(
    val userId: UUID,
    val isGuest: Boolean,
    val name: String? = null,
    val username: String? = null,
    val homeAreaId: String? = null,
    val memberSince: LocalDate = LocalDate.now(),
    val onboardedAt: Instant? = null,
) {
    val isOnboarded get() = onboardedAt != null

    val canCompleteOnboarding get() = onboardedAt == null && name != null && homeAreaId != null
}

data class Preferences(
    val cravings: List<String> = emptyList(),
    val dietary: List<Dietary> = emptyList(),
    val priceLevels: List<Int> = emptyList(),
    val notificationsEnabled: Boolean = false,
    val useLocation: Boolean = false,
)

enum class Dietary(
    val value: String,
) {
    VEGETARIAN("vegetarian"),
    VEGAN("vegan"),
    GLUTEN_FREE("gluten_free"),
    ;

    companion object {
        fun of(value: String) = entries.firstOrNull { it.value == value }
    }
}
