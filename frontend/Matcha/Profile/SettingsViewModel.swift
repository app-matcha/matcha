//
//  SettingsViewModel.swift
//  Matcha
//

import Foundation
import Observation

@MainActor @Observable
final class SettingsViewModel {
    private(set) var notificationsOn: Bool
    private(set) var useLocationOn: Bool
    /// The user turned a toggle on but iOS has the permission off, so only iOS Settings can change it.
    private(set) var isNotificationsBlocked = false
    private(set) var isLocationBlocked = false
    var isDeleteDialogPresented = false
    private(set) var isDeleting = false
    private(set) var deleteError: LocalizedStringResource?

    private let auth: any Authenticator
    private let defaults: UserDefaults
    private let profiles: ProfileService
    private let location: LocationService
    private let requestNotifications: () async -> Bool

    init(
        auth: any Authenticator = AuthService(),
        defaults: UserDefaults = .standard,
        profiles: ProfileService = .init(),
        location: LocationService = .shared,
        requestNotifications: @escaping () async -> Bool = { await NotificationService().requestPermission() }
    ) {
        self.auth = auth
        self.defaults = defaults
        self.profiles = profiles
        self.location = location
        self.requestNotifications = requestNotifications
        notificationsOn = defaults.bool(forKey: Constants.notificationsOnKey)
        useLocationOn = defaults.object(forKey: Constants.useLocationOnKey) as? Bool ?? true
    }

    func setNotifications(_ isOn: Bool) async {
        notificationsOn = isOn
        isNotificationsBlocked = false
        if isOn {
            notificationsOn = await requestNotifications()
            isNotificationsBlocked = !notificationsOn
        }
        defaults.set(notificationsOn, forKey: Constants.notificationsOnKey)
        await profiles.sync(notificationsEnabled: notificationsOn, useLocation: useLocationOn)
    }

    func setUseLocation(_ isOn: Bool) async {
        useLocationOn = isOn
        defaults.set(isOn, forKey: Constants.useLocationOnKey)
        if isOn {
            location.requestPermission()
        }
        isLocationBlocked = isOn && location.isDeniedBySystem
        await profiles.sync(notificationsEnabled: notificationsOn, useLocation: useLocationOn)
    }

    func signOut() async {
        // NOTE: signOut(scope: .local) clears the session even offline, so the error is ignored.
        try? await auth.signOut()
    }

    /// Closes the dialog and returns true once the account is gone; leaves it open on failure.
    func deleteAccount() async -> Bool {
        isDeleting = true
        deleteError = nil
        defer { isDeleting = false }
        do {
            try await auth.deleteAccount()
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
