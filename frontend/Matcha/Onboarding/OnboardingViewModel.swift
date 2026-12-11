//
//  OnboardingViewModel.swift
//  Matcha
//

import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    var path: [OnboardingRoute] = []
    private(set) var selectedCravings: Set<CravingOption> = []
    private let profiles: ProfileService

    init(profiles: ProfileService = .init()) {
        self.profiles = profiles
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
        path.append(.craving)
    }

    func continueFromCraving() {
        path.append(.notifications)
        let cravings = CravingOption.allCases.filter(selectedCravings.contains).map(\.rawValue)
        Task { await profiles.sync(cravings: cravings) }
    }

    func close() {
        path = []
    }

    func toggleCraving(_ option: CravingOption) {
        selectedCravings.formSymmetricDifference([option])
    }
}
