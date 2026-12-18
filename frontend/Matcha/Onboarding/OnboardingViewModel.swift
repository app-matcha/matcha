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

    init(
        profiles: ProfileService = .init(),
        location: LocationService = .shared,
        defaults: UserDefaults = .standard
    ) {
        self.profiles = profiles
        self.location = location
        self.defaults = defaults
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
        Task { await profiles.sync(useLocation: true) }
    }

    func continueFromCraving() {
        let cravings = CravingOption.allCases.filter(selectedCravings.contains).map(\.rawValue)
        Task { await profiles.sync(cravings: cravings) }
    }

    func toggleCraving(_ option: CravingOption) {
        selectedCravings.formSymmetricDifference([option])
    }
}
