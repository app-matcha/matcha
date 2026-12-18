//
//  OnboardingViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct OnboardingViewModelTests {
    @Test func startsOnWelcome() {
        #expect(OnboardingViewModel().path.isEmpty)
    }

    @Test func getStartedPushesName() {
        let viewModel = OnboardingViewModel()
        viewModel.getStarted()
        #expect(viewModel.path == [.name])
    }

    @Test func continueWalksNameLocationCraving() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = OnboardingViewModel(
            profiles: ProfileService(delay: .zero, usesBackend: false),
            defaults: defaults
        )
        viewModel.getStarted()
        viewModel.continueFromName("Rita")
        viewModel.continueFromLocation()
        #expect(viewModel.path == [.name, .location, .craving])
        #expect(defaults.object(forKey: Constants.useLocationOnKey) as? Bool == true)
    }

    @Test func alreadyHaveAnAccountPushesEmail() {
        let viewModel = OnboardingViewModel()
        viewModel.showSignIn()
        #expect(viewModel.path == [.continueWithEmail])
    }

    @Test func nothingStartsSelected() {
        #expect(OnboardingViewModel().selectedCravings.isEmpty)
    }

    @Test func toggleCravingAddsThenRemoves() {
        let viewModel = OnboardingViewModel()
        viewModel.toggleCraving(.seafood)
        viewModel.toggleCraving(.pizza)
        #expect(viewModel.selectedCravings == [.pizza, .seafood])
        viewModel.toggleCraving(.pizza)
        #expect(viewModel.selectedCravings == [.seafood])
    }
}
