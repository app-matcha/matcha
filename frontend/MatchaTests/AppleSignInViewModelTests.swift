//
//  AppleSignInViewModelTests.swift
//  MatchaTests
//

import AuthenticationServices
import Foundation
import Testing

@testable import Matcha

@MainActor
struct AppleSignInViewModelTests {
    private let auth = FakeAuthenticator()
    private let viewModel: AppleSignInViewModel

    init() {
        viewModel = AppleSignInViewModel(auth: auth)
    }

    @Test func dismissingTheSheetShowsNoError() async {
        #expect(await !viewModel.complete(.failure(ASAuthorizationError(.canceled))))
        #expect(viewModel.error == nil)
    }

    @Test func appleFailureShowsError() async {
        #expect(await !viewModel.complete(.failure(ASAuthorizationError(.failed))))
        #expect(viewModel.error != nil)
    }
}
