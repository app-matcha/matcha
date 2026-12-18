//
//  AuthService.swift
//  Matcha
//

import Auth
import Foundation

/// Supabase Auth. Everyone has a session: an anonymous guest from first launch, upgraded
/// in place when they add an email or Apple, so their user id never changes.
@MainActor
final class AuthService: Authenticator {
    static let client: AuthClient = {
        guard let url = URL(string: Constants.supabaseURL)?.appending(path: "auth/v1") else {
            // Unrecoverable: a typo in Constants.
            fatalError("Constants.supabaseURL is not a valid URL")
        }
        return AuthClient(
            url: url,
            headers: ["apikey": Constants.supabasePublishableKey],
            localStorage: KeychainLocalStorage(),
            emitLocalSessionAsInitialSession: true
        )
    }()

    private let client: AuthClient

    init(client: AuthClient = AuthService.client) {
        self.client = client
    }

    /// Shared so the launch observer and a code request racing after a sign-out make one guest, not two.
    private static var pendingGuests: [ObjectIdentifier: Task<Void, any Error>] = [:]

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
        let key = ObjectIdentifier(client)
        if let pending = Self.pendingGuests[key] {
            try await pending.value
            return
        }
        guard client.currentSession == nil else { return }
        let client = client
        let guest = Task { _ = try await client.signInAnonymously() }
        Self.pendingGuests[key] = guest
        defer { Self.pendingGuests[key] = nil }
        try await guest.value
    }

    func sendCode(to email: String) async throws -> EmailCodeRequest {
        do {
            return try await requestCode(for: email)
        } catch let error as AuthError where Self.rejectedSessionCodes.contains(error.errorCode) {
            // The server no longer accepts the stored session (deleted user, retired signing key):
            // start over as a fresh guest instead of failing every time.
            try? await client.signOut(scope: .local)
            try await startGuestSession()
            return try await requestCode(for: email)
        }
    }

    private static let rejectedSessionCodes: [ErrorCode] = [.badJWT, .sessionNotFound, .userNotFound]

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
        let guest = request.linksGuest ? nil : await guestToken()
        try await client.verifyOTP(email: request.email, token: code, type: request.linksGuest ? .emailChange : .email)
        await claim(guest)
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
            guest = await guestToken()
        }
        try await client.signInWithIdToken(credentials: credentials)
        await claim(guest)
    }

    private func guestToken() async -> String? {
        guard client.currentUser?.isAnonymous == true else { return nil }
        return try? await client.session.accessToken
    }

    private func claim(_ guestToken: String?) async {
        guard let guestToken else { return }
        try? await APIClient(auth: client).request("POST", "v1/me/claim-guest", body: ["guest_token": guestToken])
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
        // NOTE: always a JSON object, so the request matches the contract with or without a code.
        var body: [String: String] = [:]
        if let appleCode, !appleCode.isEmpty { body["apple_authorization_code"] = appleCode }
        try await APIClient(auth: client).request("DELETE", "v1/me", body: body)
        // The account is gone; clearing the local session can't fail the delete.
        try? await client.signOut(scope: .local)
    }
}
