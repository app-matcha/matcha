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

    @Test func newEmailLinksTheGuest() async {
        viewModel.email = " joana@mail.pt "
        let request = await viewModel.sendCode()
        #expect(request == EmailCodeRequest(email: "joana@mail.pt", linksGuest: true))
    }

    @Test func existingEmailSignsIn() async {
        auth.emailHasAccount = true
        viewModel.email = "joana@mail.pt"
        #expect(await viewModel.sendCode()?.linksGuest == false)
    }

    @Test func failureShowsError() async {
        auth.error = URLError(.notConnectedToInternet)
        viewModel.email = "joana@mail.pt"
        #expect(await viewModel.sendCode() == nil)
        #expect(viewModel.error != nil)
        #expect(!viewModel.isWorking)
    }
}
