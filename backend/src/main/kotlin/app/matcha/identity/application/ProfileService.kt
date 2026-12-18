package app.matcha.identity.application

import app.matcha.identity.PreferencesUpdated
import app.matcha.identity.ProfileActivity
import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.identity.UserOnboarded
import app.matcha.identity.UserUpgraded
import app.matcha.identity.domain.ClosedReason
import app.matcha.identity.domain.Dietary
import app.matcha.identity.domain.Preferences
import app.matcha.identity.domain.Profile
import app.matcha.identity.domain.ProfileRepository
import app.matcha.identity.domain.ProfileRules
import app.matcha.identity.domain.UsernameTakenException
import app.matcha.platform.security.AccessTokens
import app.matcha.platform.security.AccountClosedException
import app.matcha.platform.security.CurrentUser
import app.matcha.platform.web.BadRequestException
import app.matcha.platform.web.ConflictException
import org.springframework.beans.factory.ObjectProvider
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Instant
import java.time.LocalDate
import java.util.UUID

data class ProfileChanges(
    val name: String? = null,
    val username: String? = null,
    val homeAreaId: String? = null,
)

data class PreferencesInput(
    val cravings: List<String>? = null,
    val dietary: List<String>? = null,
    val priceLevels: List<Int>? = null,
    val notificationsEnabled: Boolean? = null,
    val useLocation: Boolean? = null,
)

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

data class StatsView(
    val liked: Int = 0,
    val saved: Int = 0,
    val reviews: Int = 0,
    val leaves: Int = 0,
)

data class TasteShareView(
    val category: String,
    val percent: Int,
)

data class PreferencesView(
    val cravings: List<String>,
    val dietary: List<String>,
    val priceLevels: List<Int>,
    val notificationsEnabled: Boolean,
    val useLocation: Boolean,
)

@Service
@Transactional
class ProfileService(
    private val profiles: ProfileRepository,
    private val tokens: AccessTokens,
    private val events: ApplicationEventPublisher,
    private val activity: ObjectProvider<ProfileActivity>,
) {
    fun meView(user: CurrentUser): MeView = view(current(user))

    fun preferences(user: CurrentUser): PreferencesView {
        current(user)
        return view(profiles.preferences(user.id))
    }

    fun update(
        user: CurrentUser,
        changes: ProfileChanges,
    ): MeView {
        var profile = current(user)
        changes.name?.let {
            profile =
                profile.copy(name = ProfileRules.normaliseName(it) ?: invalid("name", "1 to ${ProfileRules.MAX_NAME} characters"))
        }
        changes.homeAreaId?.let {
            profile =
                profile.copy(homeAreaId = ProfileRules.normaliseAreaId(it) ?: invalid("home_area_id", "not empty"))
        }
        changes.username?.let { raw ->
            val username = ProfileRules.normaliseUsername(raw) ?: invalid("username", "3 to 30 letters, digits, dots or underscores")
            if (profiles.usernameTaken(username, user.id)) throw usernameTaken()
            profile = profile.copy(username = username)
        }
        profile = completeOnboarding(profile)
        try {
            profiles.save(profile)
        } catch (e: UsernameTakenException) {
            throw usernameTaken(e)
        }
        return view(profile)
    }

    fun setPreferences(
        user: CurrentUser,
        input: PreferencesInput,
    ): PreferencesView {
        current(user)
        val existing = profiles.preferences(user.id)
        val cravings =
            input.cravings
                .orEmpty()
                .map { it.trim() }
                .filter { it.isNotEmpty() }
                .distinct()
        if (cravings.size > ProfileRules.MAX_CRAVINGS) invalid("cravings", "at most ${ProfileRules.MAX_CRAVINGS}")
        val allowedDietary = Dietary.entries.joinToString { it.value }
        val dietary =
            input.dietary
                .orEmpty()
                .map { Dietary.fromValue(it) ?: invalid("dietary", "one of $allowedDietary") }
                .distinct()
        val priceLevels =
            input.priceLevels
                .orEmpty()
                .distinct()
                .sorted()
        if (priceLevels.any { it !in ProfileRules.priceLevels }) invalid("price_levels", "between 1 and 4")
        val updated =
            Preferences(
                cravings = cravings,
                dietary = dietary,
                priceLevels = priceLevels,
                notificationsEnabled = input.notificationsEnabled ?: false,
                useLocation = input.useLocation ?: false,
            )
        profiles.savePreferences(user.id, updated)
        if (updated.cravings.toSet() != existing.cravings.toSet() || updated.dietary.toSet() != existing.dietary.toSet()) {
            events.publishEvent(PreferencesUpdated(user.id, updated.cravings, updated.dietary.map { it.value }))
        }
        return view(updated)
    }

    fun claimGuest(
        user: CurrentUser,
        guestToken: String,
    ) {
        user.requireAccount()
        val guest =
            tokens.verify(guestToken)?.takeIf { it.isGuest && it.id != user.id && !profiles.isClosed(it.id) }
                ?: throw invalidGuestToken()
        ensureOpen(user.id)
        profiles.createIfMissing(user.id, isGuest = false)
        val locked = profiles.lockAll(listOf(user.id, guest.id)).associateBy { it.userId }
        upgradeIfNeeded(locked[user.id] ?: throw AccountClosedException(), user)
        requireValidGuest(locked[guest.id]?.isGuest == true)
        profiles.delete(guest.id)
        profiles.close(guest.id, ClosedReason.MERGED)
        events.publishEvent(UserMerged(user.id, fromUserId = guest.id))
    }

    fun delete(user: CurrentUser) {
        if (profiles.isClosed(user.id)) return
        profiles.delete(user.id)
        profiles.close(user.id, ClosedReason.DELETED)
        events.publishEvent(UserDeleted(user.id))
    }

    private fun current(user: CurrentUser): Profile {
        ensureOpen(user.id)
        profiles.createIfMissing(user.id, user.isGuest)
        return upgradeIfNeeded(profiles.lock(user.id) ?: throw AccountClosedException(), user)
    }

    private fun ensureOpen(userId: UUID) {
        if (profiles.isClosed(userId)) throw AccountClosedException()
    }

    private fun upgradeIfNeeded(
        profile: Profile,
        user: CurrentUser,
    ): Profile {
        if (!profile.isGuest || user.isGuest) return profile
        val upgraded = profile.copy(isGuest = false)
        profiles.save(upgraded)
        events.publishEvent(UserUpgraded(user.id, method = if ("apple" in user.providers) "apple" else "email"))
        return upgraded
    }

    private fun requireValidGuest(valid: Boolean) {
        if (!valid) throw invalidGuestToken()
    }

    private fun invalidGuestToken() =
        BadRequestException("invalid_guest_token", "The guest token is invalid, expired or not a guest session")

    private fun completeOnboarding(profile: Profile): Profile {
        if (!profile.canCompleteOnboarding) return profile
        events.publishEvent(UserOnboarded(profile.userId, profile.isGuest))
        return profile.copy(onboardedAt = Instant.now())
    }

    private fun usernameTaken(cause: Throwable? = null) = ConflictException("username_taken", "That username is taken", cause = cause)

    private fun invalid(
        field: String,
        rule: String,
    ): Nothing = throw BadRequestException("invalid_request", "$field must be $rule")

    private fun view(profile: Profile): MeView {
        val counts = activity.ifAvailable?.counts(profile.userId)
        return MeView(
            id = profile.userId,
            isGuest = profile.isGuest,
            name = profile.name,
            username = profile.username,
            homeAreaId = profile.homeAreaId,
            memberSince = profile.memberSince,
            stats = StatsView(liked = counts?.liked ?: 0, saved = counts?.saved ?: 0),
            tasteShares = counts?.tasteShares.orEmpty().map { (category, percent) -> TasteShareView(category, percent) },
        )
    }

    private fun view(preferences: Preferences) =
        PreferencesView(
            cravings = preferences.cravings,
            dietary = preferences.dietary.map { it.value },
            priceLevels = preferences.priceLevels,
            notificationsEnabled = preferences.notificationsEnabled,
            useLocation = preferences.useLocation,
        )
}
