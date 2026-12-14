//
//  ContinueWithEmailViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct ContinueWithEmailViewModelTests {
    private let auth = FakeAuthenticator()
    private let viewModel: ContinueWithEmailViewModel

    init() {
        viewModel = ContinueWithEmailViewModel(auth: auth)
    }

    @Test func sendNeedsAValidEmail() {
        #expect(!viewModel.canSend)
        viewModel.email = "joana@mail"
        #expect(!viewModel.canSend)
        viewModel.email = " joana@mail.pt "
        #expect(viewModel.canSend)
    }

    @Test func sendsTheTrimmedEmail() async {
        viewModel.email = " joana@mail.pt "
        #expect(await viewModel.sendCode()?.email == "joana@mail.pt")
    }

    @Test func failureShowsError() async {
        auth.error = URLError(.notConnectedToInternet)
        viewModel.email = "joana@mail.pt"
        #expect(await viewModel.sendCode() == nil)
        #expect(viewModel.error != nil)
        #expect(!viewModel.isWorking)
    }
}
