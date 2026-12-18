//
//  SampleAuthenticator.swift
//  Matcha
//

#if DEBUG
    import Foundation

    /// A guest whose every sign-in works, so sample launches and previews never reach Supabase.
    final class SampleAuthenticator: Authenticator {
        private let guest = AccountSession(userID: UUID(), isGuest: true, email: nil)

        func sessionChanges() -> AsyncStream<AccountSession?> {
            let guest = guest
            return AsyncStream { continuation in
                continuation.yield(guest)
            }
        }

        func startGuestSession() {
            // The sample guest's session never ends.
        }

        func sendCode(to email: String) -> EmailCodeRequest {
            EmailCodeRequest(email: email, linksGuest: true)
        }

        func resendCode(for _: EmailCodeRequest) {
            // The sample code never expires.
        }

        func verifyCode(_: String, for _: EmailCodeRequest) {
            // Any code is the right one.
        }

        func continueWithApple(idToken _: String, nonce _: String) {
            // Apple always says yes.
        }

        func signOut() {
            // The sample guest stays.
        }

        func deleteAccount(authorizeWithApple _: () async throws -> String) {
            // There is no account to delete.
        }
    }
#endif
