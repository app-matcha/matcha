//
//  ContinueWithEmailViewModel.swift
//  Matcha
//

import Foundation
import Observation

@MainActor
@Observable
final class ContinueWithEmailViewModel {
    var email = ""
    private(set) var isWorking = false
    private(set) var error: LocalizedStringResource?

    private let auth: any Authenticator

    init(auth: any Authenticator = AuthService()) {
        self.auth = auth
    }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespaces)
    }

    /// Shows an inline error and sends nothing when the email doesn't look like one.
    func sendCode() async -> EmailCodeRequest? {
        guard !isWorking else { return nil }
        guard trimmedEmail.wholeMatch(of: /.+@.+\..+/) != nil else {
            error = LocalizedStringResource(
                "Enter an email like name@example.com.",
                comment: "Continue with email: error under the email field when the email is empty or malformed"
            )
            return nil
        }
        isWorking = true
        error = nil
        defer { isWorking = false }
        do {
            return try await auth.sendCode(to: trimmedEmail)
        } catch {
            // NOTE: one message; map Supabase error codes (rate limit, bad email) when one needs its own copy.
            self.error = LocalizedStringResource(
                "Couldn’t send the code. Check your email and try again.",
                comment: "Continue with email: error under the email field when the code can't be sent"
            )
            return nil
        }
    }
}
