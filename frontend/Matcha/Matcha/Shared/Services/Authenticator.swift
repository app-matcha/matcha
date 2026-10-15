//
//  Authenticator.swift
//  Matcha
//

/// The auth calls view models and `AccountStore` make; `AuthService` talks to Supabase, tests pass a fake.
@MainActor
protocol Authenticator {
    /// The current session first, then every change; `nil` when there is none.
    func sessionChanges() -> AsyncStream<AccountSession?>
    func startGuestSession() async throws
    func sendCode(to email: String) async throws -> EmailCodeRequest
    func resendCode(for request: EmailCodeRequest) async throws
    func verifyCode(_ code: String, for request: EmailCodeRequest) async throws
    func continueWithApple(idToken: String, nonce: String) async throws
    func signOut() async throws
    func deleteAccount() async throws
}
