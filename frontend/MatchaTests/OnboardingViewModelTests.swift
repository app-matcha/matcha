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

    @Test func notificationsKeepWhatIOSAnswered() async throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let allowed = OnboardingViewModel(
            profiles: ProfileService(delay: .zero, usesBackend: false),
            defaults: defaults,
            requestNotifications: { true }
        )
        await allowed.enableNotifications()
        #expect(defaults.bool(forKey: Constants.notificationsOnKey))

        let refused = OnboardingViewModel(
            profiles: ProfileService(delay: .zero, usesBackend: false),
            defaults: defaults,
            requestNotifications: { false }
        )
        await refused.enableNotifications()
        #expect(!defaults.bool(forKey: Constants.notificationsOnKey))
    }

    @Test func notNowAndSkippingLocationTurnBothOff() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = OnboardingViewModel(
            profiles: ProfileService(delay: .zero, usesBackend: false),
            defaults: defaults
        )
        viewModel.skipLocation()
        viewModel.skipNotifications()
        #expect(defaults.object(forKey: Constants.useLocationOnKey) as? Bool == false)
        #expect(defaults.object(forKey: Constants.notificationsOnKey) as? Bool == false)
    }
}
