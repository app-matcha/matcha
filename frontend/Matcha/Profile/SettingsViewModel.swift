//
//  SettingsViewModel.swift
//  Matcha
//

import AuthenticationServices
import Foundation
import OSLog
import Observation

@MainActor @Observable
final class SettingsViewModel {
    private(set) var useLocationOn: Bool
    /// The user turned the toggle on but iOS has the permission off, so only iOS Settings can change it.
    private(set) var isLocationBlocked = false
    var isSignOutConfirmationPresented = false
    var isDeleteConfirmationPresented = false
    private(set) var isDeleting = false
    private(set) var deleteError: LocalizedStringResource?
    /// Set when the server didn't take the Use my location change; the phone keeps it either way.
    private(set) var preferenceError: LocalizedStringResource?

    private let auth: any Authenticator
    private let defaults: UserDefaults
    private let profiles: any ProfileService
    private let location: LocationService
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "settings")

    init(
        auth: any Authenticator,
        profiles: any ProfileService,
        location: LocationService,
        defaults: UserDefaults = .standard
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
        refreshPermissions()
        preferenceError = nil
        do {
            try await profiles.syncUseLocation(isOn)
        } catch {
            logger.error("Couldn’t save Use my location: \(error.localizedDescription)")
            preferenceError = LocalizedStringResource(
                "Couldn’t save this setting to your account. Check your connection and try again.",
                comment: "Settings: error under Use my location when the change can't be saved to the account"
            )
        }
    }

    /// Reads what iOS allows now. Call it when Settings opens and whenever the app becomes active,
    /// since the person answers the iOS alert, or changes it in iOS Settings, outside this screen.
    func refreshPermissions() {
        isLocationBlocked = useLocationOn && location.isDeniedBySystem
    }

    func signOut() async {
        do {
            try await auth.signOut()
        } catch {
            // NOTE: signing out clears the session on the phone even offline, so there's nothing to show.
            logger.error("Sign-out failed: \(error.localizedDescription)")
        }
    }

    /// Returns true once the account is gone; on failure sets `deleteError`.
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
                comment: "Settings: error under Delete Account when deleting fails"
            )
            return false
        }
        return true
    }
}
