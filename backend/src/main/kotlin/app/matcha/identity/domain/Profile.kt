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

    val isReadyToFinishOnboarding get() = onboardedAt == null && name != null
}
