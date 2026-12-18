//
//  FakeAuthenticator.swift
//  MatchaTests
//

import Foundation
@testable import Matcha

/// Succeeds unless `error` is set, so view model tests never reach Supabase.
@MainActor
final class FakeAuthenticator: Authenticator {
    var error: (any Error)?
    var emailHasAccount = false
    /// Makes `deleteAccount` ask for an Apple code, like an account linked to Apple.
    var linksApple = false
    private(set) var deletedWithAppleCode: String?
    private(set) var resendCount = 0
    private(set) var appleNonce: String?
    private(set) var guestSessionCount = 0
    /// Yield sessions here, then `finish()` so `AccountStore.observe` returns.
    let sessions: AsyncStream<AccountSession?>.Continuation
    private let sessionStream: AsyncStream<AccountSession?>

    init() {
        (sessionStream, sessions) = AsyncStream.makeStream()
    }

    func sessionChanges() -> AsyncStream<AccountSession?> { sessionStream }

    func startGuestSession() async throws {
        guestSessionCount += 1
        try check()
    }

    func sendCode(to email: String) async throws -> EmailCodeRequest {
        try check()
        return EmailCodeRequest(email: email, linksGuest: !emailHasAccount)
    }

    func resendCode(for request: EmailCodeRequest) async throws {
        resendCount += 1
        try check()
    }

    func verifyCode(_ code: String, for request: EmailCodeRequest) async throws { try check() }

    func continueWithApple(idToken: String, nonce: String) async throws {
        appleNonce = nonce
        try check()
    }

    func signOut() async throws { try check() }

    func deleteAccount(authorizeWithApple: () async throws -> String) async throws {
        if linksApple { deletedWithAppleCode = try await authorizeWithApple() }
        try check()
    }

    private func check() throws {
        if let error { throw error }
    }
}
