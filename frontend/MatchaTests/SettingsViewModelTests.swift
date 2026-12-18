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

    @Test func deleteAccountSucceedsAndClosesDialog() async {
        viewModel.isDeleteDialogPresented = true
        #expect(await viewModel.deleteAccount { "code" })
        #expect(!viewModel.isDeleteDialogPresented)
        #expect(!viewModel.isDeleting)
    }

    @Test func failedDeleteKeepsDialogOpen() async {
        auth.error = URLError(.timedOut)
        viewModel.isDeleteDialogPresented = true
        #expect(await !viewModel.deleteAccount { "code" })
        #expect(viewModel.isDeleteDialogPresented)
        #expect(viewModel.deleteError != nil)
    }

    @Test func appleAccountSendsAFreshCode() async {
        auth.linksApple = true
        #expect(await viewModel.deleteAccount { "fresh-code" })
        #expect(auth.deletedWithAppleCode == "fresh-code")
    }

    @Test func cancelledAppleSheetKeepsDialogOpenWithoutError() async {
        auth.linksApple = true
        viewModel.isDeleteDialogPresented = true
        #expect(await !viewModel.deleteAccount { throw ASAuthorizationError(.canceled) })
        #expect(viewModel.isDeleteDialogPresented)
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
}
