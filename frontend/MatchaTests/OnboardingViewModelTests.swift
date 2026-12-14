//
//  OnboardingViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct OnboardingViewModelTests {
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
