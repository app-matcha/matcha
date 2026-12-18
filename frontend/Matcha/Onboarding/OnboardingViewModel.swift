//
//  OnboardingViewModel.swift
//  Matcha
//

import Foundation
import OSLog
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    var path: [OnboardingRoute] = []
    private(set) var selectedCravings: Set<CravingOption> = []
    private let profiles: any ProfileService
    private let location: LocationService
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "onboarding")

    init(profiles: any ProfileService, location: LocationService, defaults: UserDefaults = .standard) {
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
        sync("name") { try await $0.syncName(name) }
    }

    func continueFromLocation() {
        defaults.set(true, forKey: Constants.useLocationOnKey)
        location.requestPermission()
        path.append(.craving)
        sync("Use my location") { try await $0.syncUseLocation(true) }
    }

    func continueFromCraving() {
        let cravings = CravingOption.allCases.filter(selectedCravings.contains).map(\.rawValue)
        sync("cravings") { try await $0.syncCravings(cravings) }
    }

    func toggleCraving(_ option: CravingOption) {
        selectedCravings.formSymmetricDifference([option])
    }

    /// Sends an onboarding answer to the account without holding up the next step. The phone keeps the answer
    /// either way, and Settings can send it again, so a failure is only logged.
    private func sync(_ answer: String, _ write: @escaping (any ProfileService) async throws -> Void) {
        let profiles = profiles
        Task {
            do {
                try await write(profiles)
            } catch {
                logger.error("Couldn’t save the onboarding \(answer): \(error.localizedDescription)")
            }
        }
    }
}
