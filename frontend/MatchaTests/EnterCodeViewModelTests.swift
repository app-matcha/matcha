//
//  EnterCodeViewModelTests.swift
//  MatchaTests
//

import Auth
import Foundation
import Testing

@testable import Matcha

@MainActor
struct EnterCodeViewModelTests {
    private let auth = FakeAuthenticator()
    private let start = Date(timeIntervalSince1970: 1_000)
    private let viewModel: EnterCodeViewModel
    private let wrongCode = AuthError.api(
        message: "Token has expired or is invalid",
        errorCode: .otpExpired,
        underlyingData: Data(),
        underlyingResponse: HTTPURLResponse()
    )

    init() {
        let request = EmailCodeRequest(email: "joana@mail.pt", linksGuest: true)
        viewModel = EnterCodeViewModel(request: request, auth: auth, now: start)
    }

    @Test func keepsOnlySixDigits() {
        viewModel.code = "48 29-1735"
        #expect(viewModel.code == "482917")
        #expect(viewModel.isComplete)
    }

    @Test func rightCodeVerifies() async {
        viewModel.code = "482917"
        #expect(await viewModel.verify())
        #expect(!viewModel.isWrongCode)
        #expect(!viewModel.verifyFailed)
    }

    @Test func incompleteCodeDoesNotVerify() async {
        viewModel.code = "482"
        #expect(await !viewModel.verify())
    }

    @Test func wrongCodeShowsMismatch() async {
        auth.error = wrongCode
        viewModel.code = "000000"
        #expect(await !viewModel.verify())
        #expect(viewModel.isWrongCode)
        #expect(!viewModel.verifyFailed)
        #expect(!viewModel.isWorking)
    }

    @Test func connectionErrorIsNotAMismatch() async {
        auth.error = URLError(.notConnectedToInternet)
        viewModel.code = "482917"
        #expect(await !viewModel.verify())
        #expect(viewModel.verifyFailed)
        #expect(!viewModel.isWrongCode)
    }

    @Test func signInWhoseGuestHistoryStayedBehindStillSignsIn() async {
        auth.error = GuestClaimError(underlying: APIProblem(status: 500))
        viewModel.code = "482917"

        #expect(await viewModel.verify())
        #expect(!viewModel.verifyFailed)
    }

    @Test func resendWaitsThirtySeconds() {
        #expect(viewModel.resendAvailableAt == start + 30)
    }

    @Test(arguments: [true, false])
    func resendClearsTheErrorAndRestartsTheWait(wasWrongCode: Bool) async {
        auth.error = wasWrongCode ? wrongCode : URLError(.notConnectedToInternet)
        viewModel.code = "000000"
        _ = await viewModel.verify()
        auth.error = nil
        await viewModel.resend(now: start + 100)
        #expect(viewModel.code.isEmpty)
        #expect(!viewModel.isWrongCode)
        #expect(!viewModel.verifyFailed)
        #expect(viewModel.resendAvailableAt == start + 130)
        #expect(auth.resendCount == 1)
    }

    @Test func failedResendKeepsTheCodeAndSaysSo() async {
        viewModel.code = "482"
        auth.error = URLError(.notConnectedToInternet)
        await viewModel.resend(now: start + 100)
        #expect(viewModel.resendFailed)
        #expect(viewModel.code == "482")
        #expect(viewModel.resendAvailableAt == start + 30)
    }
}
