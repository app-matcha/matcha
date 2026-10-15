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

    func getStarted() {
        path = [.name]
    }

    func showSignIn() {
        path.append(.continueWithEmail)
    }

    func continueFromName() {
        path.append(.location)
    }

    func continueFromLocation() {
        path.append(.craving)
    }

    func continueFromCraving() {
        path.append(.notifications)
    }

    func close() {
        path = []
    }

    func toggleCraving(_ option: CravingOption) {
        selectedCravings.formSymmetricDifference([option])
    }
}
