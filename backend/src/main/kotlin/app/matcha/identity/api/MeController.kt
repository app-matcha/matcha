package app.matcha.identity.api

import app.matcha.identity.application.AccountDeletion
import app.matcha.identity.application.GuestClaims
import app.matcha.identity.application.MeView
import app.matcha.identity.application.PreferenceService
import app.matcha.identity.application.PreferencesInput
import app.matcha.identity.application.PreferencesView
import app.matcha.identity.application.ProfileChanges
import app.matcha.identity.application.ProfileService
import app.matcha.platform.security.CurrentUser
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController

@RestController
@RequestMapping("/v1/me")
class MeController(
    private val profiles: ProfileService,
    private val preferences: PreferenceService,
    private val guests: GuestClaims,
    private val accounts: AccountDeletion,
) {
    @GetMapping
    fun getMe(user: CurrentUser): MeView = profiles.meView(user)

    @PatchMapping
    fun update(
        user: CurrentUser,
        @RequestBody changes: ProfileChanges,
    ): MeView = profiles.update(user, changes)

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun delete(
        user: CurrentUser,
        @RequestBody(required = false) request: DeleteMeRequest?,
    ) {
        accounts.delete(user, request?.appleAuthorizationCode)
    }

    @GetMapping("/preferences")
    fun preferences(user: CurrentUser): PreferencesView = preferences.preferences(user)

    @PutMapping("/preferences")
    fun setPreferences(
        user: CurrentUser,
        @RequestBody input: PreferencesInput,
    ): PreferencesView = preferences.setPreferences(user, input)

    @PostMapping("/claim-guest")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    fun claimGuest(
        user: CurrentUser,
        @RequestBody request: ClaimGuestRequest,
    ) {
        guests.claimGuest(user, request.guestToken)
    }
}
