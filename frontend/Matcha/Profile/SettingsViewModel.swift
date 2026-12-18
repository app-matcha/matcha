//
//  SettingsViewModel.swift
//  Matcha
//

import AuthenticationServices
import Foundation
import Observation

@MainActor @Observable
final class SettingsViewModel {
    private(set) var useLocationOn: Bool
    /// The user turned the toggle on but iOS has the permission off, so only iOS Settings can change it.
    private(set) var isLocationBlocked = false
    var isDeleteDialogPresented = false
    private(set) var isDeleting = false
    private(set) var deleteError: LocalizedStringResource?

    private let auth: any Authenticator
    private let defaults: UserDefaults
    private let profiles: ProfileService
    private let location: LocationService

    init(
        auth: any Authenticator = AuthService(),
        defaults: UserDefaults = .standard,
        profiles: ProfileService = .init(),
        location: LocationService = .shared
    ) {
        self.auth = auth
        self.defaults = defaults
        self.profiles = profiles
        self.location = location
        useLocationOn = defaults.object(forKey: Constants.useLocationOnKey) as? Bool ?? true
    }

    func setUseLocation(_ isOn: Bool) async {
        useLocationOn = isOn
        defaults.set(isOn, forKey: Constants.useLocationOnKey)
        if isOn {
            location.requestPermission()
        }
        isLocationBlocked = isOn && location.isDeniedBySystem
        await profiles.sync(useLocation: useLocationOn)
    }

    func signOut() async {
        // NOTE: signOut(scope: .local) clears the session even offline, so the error is ignored.
        try? await auth.signOut()
    }

    /// Closes the dialog and returns true once the account is gone; leaves it open on failure.
    /// `authorizeWithApple` returns a fresh Sign in with Apple code, asked only for an account linked to Apple.
    func deleteAccount(authorizeWithApple: () async throws -> String) async -> Bool {
        isDeleting = true
        deleteError = nil
        defer { isDeleting = false }
        do {
            try await auth.deleteAccount(authorizeWithApple: authorizeWithApple)
        } catch let error as ASAuthorizationError where error.code == .canceled {
            return false
        } catch {
            deleteError = LocalizedStringResource(
                "Couldn’t delete your account. Check your connection and try again.",
                comment: "Delete account dialog: error when deleting fails"
            )
            return false
        }
        isDeleteDialogPresented = false
        return true
    }
}
