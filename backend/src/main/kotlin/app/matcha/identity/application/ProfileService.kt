package app.matcha.identity.application

import app.matcha.identity.ProfileActivity
import app.matcha.identity.UserDeleted
import app.matcha.identity.UserOnboarded
import app.matcha.identity.domain.ClosedReason
import app.matcha.identity.domain.Profile
import app.matcha.identity.domain.ProfileRepository
import app.matcha.identity.domain.ProfileRules
import app.matcha.identity.domain.UsernameTakenException
import app.matcha.platform.errors.ConflictException
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.security.CurrentUser
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.time.Instant

@Service
@Transactional
class ProfileService(
    private val profiles: ProfileRepository,
    private val access: ProfileAccess,
    private val events: ApplicationEventPublisher,
    private val activity: ProfileActivity,
) {
    fun meView(user: CurrentUser): MeView = view(access.current(user))

    fun update(
        user: CurrentUser,
        changes: ProfileChanges,
    ): MeView {
        var profile = access.current(user)
        changes.name?.let { name ->
            profile =
                profile.copy(
                    name =
                        ProfileRules.normaliseName(name) ?: invalid(field = "name", rule = "1 to ${ProfileRules.MAX_NAME} characters"),
                )
        }
        changes.homeAreaId?.let { areaId ->
            profile =
                profile.copy(homeAreaId = ProfileRules.normaliseAreaId(areaId) ?: invalid(field = "home_area_id", rule = "not empty"))
        }
        changes.username?.let { raw ->
            val username =
                ProfileRules.normaliseUsername(raw) ?: invalid(field = "username", rule = "3 to 30 letters, digits, dots or underscores")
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

    fun delete(user: CurrentUser) {
        if (profiles.isClosed(user.id)) return
        profiles.delete(user.id)
        profiles.close(user.id, ClosedReason.DELETED)
        events.publishEvent(UserDeleted(user.id))
    }

    private fun completeOnboarding(profile: Profile): Profile {
        if (!profile.isReadyToFinishOnboarding) return profile
        events.publishEvent(UserOnboarded(profile.userId, profile.isGuest))
        return profile.copy(onboardedAt = Instant.now())
    }

    private fun usernameTaken(cause: Throwable? = null) =
        ConflictException(code = "username_taken", message = "That username is taken", cause = cause)

    private fun invalid(
        field: String,
        rule: String,
    ): Nothing = throw InvalidRequestException("$field must be $rule")

    private fun view(profile: Profile): MeView {
        val counts = activity.counts(profile.userId)
        return MeView(
            id = profile.userId,
            isGuest = profile.isGuest,
            name = profile.name,
            username = profile.username,
            homeAreaId = profile.homeAreaId,
            memberSince = profile.memberSince,
            stats = StatsView(liked = counts.liked, saved = counts.saved),
            tasteShares = counts.tasteShares.map { (category, percent) -> TasteShareView(category = category, percent = percent) },
        )
    }
}
