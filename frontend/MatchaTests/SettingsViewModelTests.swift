//
//  SettingsViewModelTests.swift
//  MatchaTests
//

import AuthenticationServices
import Foundation
import Testing

@testable import Matcha

@MainActor
struct SettingsViewModelTests {
    private let auth = FakeAuthenticator()
    private let defaults: UserDefaults
    private let viewModel: SettingsViewModel

    init() throws {
        defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        viewModel = Self.makeViewModel(auth: auth, defaults: defaults)
    }

    private static func makeViewModel(auth: FakeAuthenticator, defaults: UserDefaults) -> SettingsViewModel {
        SettingsViewModel(auth: auth, defaults: defaults, profiles: ProfileService(delay: .zero, usesBackend: false))
    }

    @Test func deleteAccountSucceeds() async {
        #expect(await viewModel.deleteAccount { "code" })
        #expect(!viewModel.isDeleting)
        #expect(viewModel.deleteError == nil)
    }

    @Test func failedDeleteShowsError() async {
        auth.error = URLError(.timedOut)
        #expect(await !viewModel.deleteAccount { "code" })
        #expect(viewModel.deleteError != nil)
        #expect(!viewModel.isDeleting)
    }

    @Test func retryClearsTheDeleteError() async {
        auth.error = URLError(.timedOut)
        _ = await viewModel.deleteAccount { "code" }
        auth.error = nil
        #expect(await viewModel.deleteAccount { "code" })
        #expect(viewModel.deleteError == nil)
    }

    @Test func appleAccountSendsAFreshCode() async {
        auth.linksApple = true
        #expect(await viewModel.deleteAccount { "fresh-code" })
        #expect(auth.deletedWithAppleCode == "fresh-code")
    }

    @Test func cancelledAppleSheetShowsNoError() async {
        auth.linksApple = true
        #expect(await !viewModel.deleteAccount { throw ASAuthorizationError(.canceled) })
        #expect(viewModel.deleteError == nil)
    }

    @Test func locationStartsOn() {
        #expect(viewModel.useLocationOn)
    }

    @Test func turningLocationOffIsKept() async {
        await viewModel.setUseLocation(false)
        #expect(!viewModel.useLocationOn)
        #expect(!viewModel.isLocationBlocked)
        #expect(!Self.makeViewModel(auth: auth, defaults: defaults).useLocationOn)
    }

    @Test func locationTurnedOffIsNeverBlocked() async {
        await viewModel.setUseLocation(false)
        viewModel.refreshPermissions()
        #expect(!viewModel.isLocationBlocked)
    }
}
