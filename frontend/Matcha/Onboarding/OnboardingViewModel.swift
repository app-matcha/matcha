//
//  OnboardingViewModel.swift
//  Matcha
//

import Foundation
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    var path: [OnboardingRoute] = []
    private(set) var selectedCravings: Set<CravingOption> = []
    private let profiles: ProfileService
    private let location: LocationService
    private let defaults: UserDefaults
    private let requestNotifications: () async -> Bool

    init(
        profiles: ProfileService = .init(),
        location: LocationService = .shared,
        defaults: UserDefaults = .standard,
        requestNotifications: @escaping () async -> Bool = { await NotificationService().requestPermission() }
    ) {
        self.profiles = profiles
        self.location = location
        self.defaults = defaults
        self.requestNotifications = requestNotifications
    }

    func getStarted() {
        path = [.name]
    }

    func showSignIn() {
        path.append(.continueWithEmail)
    }

    func continueFromName(_ name: String) {
        path.append(.location)
        Task { await profiles.sync(name: name) }
    }

    func continueFromLocation() {
        defaults.set(true, forKey: Constants.useLocationOnKey)
        location.requestPermission()
        path.append(.craving)
    }

    func skipLocation() {
        defaults.set(false, forKey: Constants.useLocationOnKey)
        path.append(.craving)
    }

    func continueFromCraving() {
        path.append(.notifications)
        let cravings = CravingOption.allCases.filter(selectedCravings.contains).map(\.rawValue)
        Task { await profiles.sync(cravings: cravings) }
    }

    /// Asks iOS for permission and keeps the answer as the Notifications setting.
    func enableNotifications() async {
        setNotifications(await requestNotifications())
    }

    func skipNotifications() {
        setNotifications(false)
    }

    func close() {
        path = []
    }

    func toggleCraving(_ option: CravingOption) {
        selectedCravings.formSymmetricDifference([option])
    }

    private func setNotifications(_ isOn: Bool) {
        defaults.set(isOn, forKey: Constants.notificationsOnKey)
        let useLocation = location.isOnForUser
        Task { await profiles.sync(notificationsEnabled: isOn, useLocation: useLocation) }
    }
}
