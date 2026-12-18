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
    private let profiles = FailingProfileService()
    private let defaults: UserDefaults
    private let viewModel: SettingsViewModel

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "SettingsViewModelTests-\(UUID().uuidString)"))
        viewModel = Self.makeViewModel(auth: auth, profiles: profiles, defaults: defaults)
    }

    private static func makeViewModel(
        auth: FakeAuthenticator,
        profiles: FailingProfileService,
        defaults: UserDefaults
    ) -> SettingsViewModel {
        SettingsViewModel(
            auth: auth, profiles: profiles, location: LocationService(defaults: defaults), defaults: defaults)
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
        #expect(!Self.makeViewModel(auth: auth, profiles: profiles, defaults: defaults).useLocationOn)
        #expect(viewModel.preferenceError == nil)
    }

    @Test func refusedLocationChangeIsKeptOnThePhoneAndExplained() async {
        profiles.error = URLError(.notConnectedToInternet)

        await viewModel.setUseLocation(false)

        #expect(!viewModel.useLocationOn)
        #expect(viewModel.preferenceError != nil)
        #expect(defaults.object(forKey: Constants.useLocationOnKey) as? Bool == false)
    }

    @Test func failedSignOutIsNotShown() async {
        auth.error = URLError(.timedOut)

        await viewModel.signOut()

        #expect(viewModel.deleteError == nil)
    }

    @Test func locationTurnedOffIsNeverBlocked() async {
        await viewModel.setUseLocation(false)
        viewModel.refreshPermissions()
        #expect(!viewModel.isLocationBlocked)
    }
}
