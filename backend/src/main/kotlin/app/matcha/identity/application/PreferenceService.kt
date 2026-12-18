package app.matcha.identity.application

import app.matcha.identity.PreferencesUpdated
import app.matcha.identity.domain.Dietary
import app.matcha.identity.domain.PreferenceRepository
import app.matcha.identity.domain.Preferences
import app.matcha.identity.domain.ProfileRules
import app.matcha.platform.errors.InvalidRequestException
import app.matcha.platform.security.CurrentUser
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

/** What a person told the app about their taste, diet, budget and permissions. */
@Service
@Transactional
class PreferenceService(
    private val stored: PreferenceRepository,
    private val access: ProfileAccess,
    private val events: ApplicationEventPublisher,
) {
    fun preferences(user: CurrentUser): PreferencesView {
        access.current(user)
        return view(stored.preferences(user.id))
    }

    /** Replaces the preferences; a change to cravings or diet is announced, since it changes the taste profile. */
    fun setPreferences(
        user: CurrentUser,
        input: PreferencesInput,
    ): PreferencesView {
        access.current(user)
        val existing = stored.preferences(user.id)
        val cravings = input.cravings.orEmpty().cleaned()
        if (cravings.size > ProfileRules.MAX_CRAVINGS) invalid(field = "cravings", rule = "at most ${ProfileRules.MAX_CRAVINGS}")
        val dietary =
            input.dietary
                .orEmpty()
                .asSequence()
                .map(::dietary)
                .distinct()
                .toList()
        val priceLevels =
            input.priceLevels
                .orEmpty()
                .toSortedSet()
                .toList()
        if (priceLevels.any { it !in ProfileRules.priceLevels }) invalid(field = "price_levels", rule = "between 1 and 4")
        val updated =
            Preferences(
                cravings = cravings,
                dietary = dietary,
                priceLevels = priceLevels,
                areNotificationsEnabled = input.areNotificationsEnabled ?: false,
                isUsingLocation = input.isUsingLocation ?: false,
            )
        stored.savePreferences(user.id, updated)
        if (updated.cravings.toSet() != existing.cravings.toSet() || updated.dietary.toSet() != existing.dietary.toSet()) {
            events.publishEvent(
                PreferencesUpdated(userId = user.id, cravings = updated.cravings, dietary = updated.dietary.map { it.value }),
            )
        }
        return view(updated)
    }

    private fun List<String>.cleaned(): List<String> = mapNotNull { it.trim().ifEmpty { null } }.distinct()

    private fun dietary(value: String): Dietary =
        Dietary.fromValue(value) ?: invalid(field = "dietary", rule = "one of ${Dietary.entries.joinToString { it.value }}")

    private fun invalid(
        field: String,
        rule: String,
    ): Nothing = throw InvalidRequestException("$field must be $rule")

    private fun view(preferences: Preferences) =
        PreferencesView(
            cravings = preferences.cravings,
            dietary = preferences.dietary.map { it.value },
            priceLevels = preferences.priceLevels,
            areNotificationsEnabled = preferences.areNotificationsEnabled,
            isUsingLocation = preferences.isUsingLocation,
        )
}
