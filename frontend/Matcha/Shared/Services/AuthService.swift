//
//  AuthService.swift
//  Matcha
//

import Auth
import Foundation
import OSLog

/// Supabase Auth. Everyone has a session: an anonymous guest from first launch, upgraded
/// in place when they add an email or Apple, so their user id never changes.
final class AuthService: Authenticator, APICredentials {
    private let client: AuthClient
    private let backendURL: URL
    private let urlSession: URLSession
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "auth")

    /// Shared by the launch observer, a code request racing after a sign-out and the first API call, so they make
    /// one guest, not two.
    private var pendingGuest: Task<Void, any Error>?

    init(client: AuthClient, backendURL: URL, urlSession: URLSession) {
        self.client = client
        self.backendURL = backendURL
        self.urlSession = urlSession
    }

    private var api: APIClient {
        APIClient(baseURL: backendURL, session: urlSession, credentials: self)
    }

    private static let rejectedSessionCodes: [ErrorCode] = [.badJWT, .sessionNotFound, .userNotFound]

    func sessionChanges() -> AsyncStream<AccountSession?> {
        let changes = client.authStateChanges
        return AsyncStream { continuation in
            let task = Task {
                for await change in changes {
                    continuation.yield(
                        change.session.map { session in
                            AccountSession(
                                userID: session.user.id, isGuest: session.user.isAnonymous, email: session.user.email)
                        })
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func startGuestSession() async throws {
        if let pendingGuest {
            try await pendingGuest.value
            return
        }
        guard client.currentSession == nil else { return }
        let client = client
        let guest = Task { _ = try await client.signInAnonymously() }
        pendingGuest = guest
        defer { pendingGuest = nil }
        try await guest.value
    }

    func accessToken() async throws -> String {
        if client.currentSession == nil {
            try await startGuestSession()
        }
        return try await client.session.accessToken
    }

    /// The account was deleted elsewhere: forget it here, and the next request starts a guest.
    func accountClosed() async {
        do {
            try await client.signOut(scope: .local)
        } catch {
            logger.error("Couldn’t clear the closed account’s session: \(error.localizedDescription)")
        }
    }

    func sendCode(to email: String) async throws -> EmailCodeRequest {
        do {
            return try await requestCode(for: email)
        } catch let error as AuthError where Self.rejectedSessionCodes.contains(error.errorCode) {
            // The server no longer accepts the stored session (deleted user, retired signing key):
            // start over as a fresh guest instead of failing every time.
            try await client.signOut(scope: .local)
            try await startGuestSession()
            return try await requestCode(for: email)
        }
    }

    private func requestCode(for email: String) async throws -> EmailCodeRequest {
        if client.currentSession == nil { try await startGuestSession() }
        // NOTE: a real account can survive a reinstall in the Keychain; updating its email would change it.
        guard client.currentUser?.isAnonymous == true else {
            try await client.signInWithOTP(email: email)
            return EmailCodeRequest(email: email, linksGuest: false)
        }
        do {
            try await client.update(user: UserAttributes(email: email))
            return EmailCodeRequest(email: email, linksGuest: true)
        } catch let error as AuthError where error.errorCode == .emailExists {
            try await client.signInWithOTP(email: email, shouldCreateUser: false)
            return EmailCodeRequest(email: email, linksGuest: false)
        }
    }

    func resendCode(for request: EmailCodeRequest) async throws {
        if request.linksGuest {
            // NOTE: resend(type: .emailChange) finds the user by their current email, which a guest
            // doesn't have, so it silently sends nothing; asking for the change again sends a new code.
            try await client.update(user: UserAttributes(email: request.email))
        } else {
            try await client.signInWithOTP(email: request.email)
        }
    }

    func verifyCode(_ code: String, for request: EmailCodeRequest) async throws {
        let guest = request.linksGuest ? nil : try await guestToken()
        try await client.verifyOTP(email: request.email, token: code, type: request.linksGuest ? .emailChange : .email)
        try await claim(guest)
    }

    /// Links Apple to the guest; if that Apple ID or its email already has an account, signs into it.
    func continueWithApple(idToken: String, nonce: String) async throws {
        let credentials = OpenIDConnectCredentials(provider: .apple, idToken: idToken, nonce: nonce)
        var guest: String?
        if client.currentUser?.isAnonymous == true {
            do {
                try await client.linkIdentityWithIdToken(credentials: credentials)
                return
            } catch let error as AuthError where [.identityAlreadyExists, .emailExists].contains(error.errorCode) {
                // NOTE: the Apple ID already has an account, so the guest signs in to it below instead.
            }
            guest = try await guestToken()
        }
        try await client.signInWithIdToken(credentials: credentials)
        try await claim(guest)
    }

    private func guestToken() async throws -> String? {
        guard client.currentUser?.isAnonymous == true else { return nil }
        return try await client.session.accessToken
    }

    /// Throws `GuestClaimError` when the sign-in worked but the guest's history stayed behind.
    private func claim(_ guestToken: String?) async throws {
        guard let guestToken else { return }
        do {
            try await api.send(API.claimGuest(token: guestToken))
        } catch {
            throw GuestClaimError(underlying: error)
        }
    }

    /// Signs out this phone only, so the person's other devices stay signed in.
    func signOut() async throws {
        try await client.signOut(scope: .local)
    }

    /// Only the backend holds the key that can delete a Supabase user, and the Apple key that revokes
    /// Sign in with Apple (App Review 5.1.1(v)), which needs a fresh code because Apple's expire in minutes.
    func deleteAccount(authorizeWithApple: () async throws -> String) async throws {
        var appleCode: String?
        if client.currentUser?.identities?.contains(where: { $0.provider == "apple" }) == true {
            appleCode = try await authorizeWithApple()
        }
        try await api.send(API.deleteAccount(appleAuthorizationCode: appleCode?.isEmpty == false ? appleCode : nil))
        // NOTE: the account is gone, so a failure to clear the local session can't fail the delete.
        await accountClosed()
    }
}
