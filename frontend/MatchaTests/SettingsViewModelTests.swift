//
//  SettingsViewModelTests.swift
//  MatchaTests
//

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
        viewModel = Self.makeViewModel(auth: auth, defaults: defaults, granting: true)
    }

    private func makeViewModel(granting: Bool) -> SettingsViewModel {
        Self.makeViewModel(auth: auth, defaults: defaults, granting: granting)
    }

    private static func makeViewModel(
        auth: FakeAuthenticator,
        defaults: UserDefaults,
        granting: Bool
    ) -> SettingsViewModel {
        SettingsViewModel(
            auth: auth,
            defaults: defaults,
            profiles: ProfileService(delay: .zero, usesBackend: false),
            requestNotifications: { granting }
        )
    }

    @Test func deleteAccountSucceedsAndClosesDialog() async {
        viewModel.isDeleteDialogPresented = true
        #expect(await viewModel.deleteAccount())
        #expect(!viewModel.isDeleteDialogPresented)
        #expect(!viewModel.isDeleting)
    }

    @Test func failedDeleteKeepsDialogOpen() async {
        auth.error = URLError(.timedOut)
        viewModel.isDeleteDialogPresented = true
        #expect(await !viewModel.deleteAccount())
        #expect(viewModel.isDeleteDialogPresented)
        #expect(viewModel.deleteError != nil)
    }

    @Test func locationStartsOnAndNotificationsOff() {
        #expect(viewModel.useLocationOn)
        #expect(!viewModel.notificationsOn)
    }

    @Test func allowedNotificationsStayOnAfterReopening() async {
        await viewModel.setNotifications(true)
        #expect(viewModel.notificationsOn)
        #expect(!viewModel.isNotificationsBlocked)
        #expect(makeViewModel(granting: true).notificationsOn)
    }

    @Test func notificationsRefusedByIOSStayOffWithANote() async {
        let refused = makeViewModel(granting: false)
        await refused.setNotifications(true)
        #expect(!refused.notificationsOn)
        #expect(refused.isNotificationsBlocked)
        #expect(!makeViewModel(granting: true).notificationsOn)
    }

    @Test func turningLocationOffIsKept() async {
        await viewModel.setUseLocation(false)
        #expect(!viewModel.useLocationOn)
        #expect(!viewModel.isLocationBlocked)
        #expect(!makeViewModel(granting: true).useLocationOn)
    }
}
