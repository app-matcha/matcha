//
//  OnboardingViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct OnboardingViewModelTests {
    private let defaults: UserDefaults
    private let profiles = FailingProfileService()
    private let viewModel: OnboardingViewModel

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "OnboardingViewModelTests-\(UUID().uuidString)"))
        viewModel = OnboardingViewModel(
            profiles: profiles,
            location: LocationService(defaults: defaults),
            defaults: defaults
        )
    }

    @Test func startsOnWelcomeWithNothingSelected() {
        #expect(viewModel.path.isEmpty)
        #expect(viewModel.selectedCravings.isEmpty)
    }

    @Test func continueWalksNameLocationCraving() {
        viewModel.getStarted()
        viewModel.continueFromName("Rita")
        viewModel.continueFromLocation()

        #expect(viewModel.path == [.name, .location, .craving])
        #expect(defaults.object(forKey: Constants.useLocationOnKey) as? Bool == true)
    }

    @Test func failedSyncStillMovesOn() {
        profiles.error = URLError(.notConnectedToInternet)
        viewModel.getStarted()

        viewModel.continueFromName("Rita")

        #expect(viewModel.path == [.name, .location])
    }

    @Test func alreadyHaveAnAccountPushesEmail() {
        viewModel.showSignIn()

        #expect(viewModel.path == [.continueWithEmail])
    }

    @Test func toggleCravingAddsThenRemoves() {
        viewModel.toggleCraving(.seafood)
        viewModel.toggleCraving(.pizza)
        #expect(viewModel.selectedCravings == [.pizza, .seafood])

        viewModel.toggleCraving(.pizza)
        #expect(viewModel.selectedCravings == [.seafood])
    }
}
