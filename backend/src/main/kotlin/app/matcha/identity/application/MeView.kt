package app.matcha.identity.application

import java.time.LocalDate
import java.util.UUID

data class MeView(
    val id: UUID,
    val isGuest: Boolean,
    val name: String?,
    val username: String?,
    val homeAreaId: String?,
    val memberSince: LocalDate,
    val stats: StatsView,
    val tasteShares: List<TasteShareView>,
)
