//
//  OnboardingViewModelTests.swift
//  MatchaTests
//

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

    @Test func continueWalksNameLocationCravingNotifications() {
        let viewModel = OnboardingViewModel()
        viewModel.getStarted()
        viewModel.continueFromName("Rita")
        viewModel.continueFromLocation()
        viewModel.continueFromCraving()
        #expect(viewModel.path == [.name, .location, .craving, .notifications])
    }

    @Test func alreadyHaveAnAccountPushesEmail() {
        let viewModel = OnboardingViewModel()
        viewModel.showSignIn()
        #expect(viewModel.path == [.continueWithEmail])
    }

    @Test func closeReturnsToWelcome() {
        let viewModel = OnboardingViewModel()
        viewModel.getStarted()
        viewModel.continueFromLocation()
        viewModel.close()
        #expect(viewModel.path.isEmpty)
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
