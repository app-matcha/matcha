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
    private let viewModel: SettingsViewModel

    init() {
        viewModel = SettingsViewModel(auth: auth)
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

    @Test func togglesStartOn() {
        #expect(viewModel.notificationsOn)
        #expect(viewModel.useLocationOn)
    }
}
