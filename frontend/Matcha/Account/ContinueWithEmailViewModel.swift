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

    var canSend: Bool {
        trimmedEmail.wholeMatch(of: /.+@.+\..+/) != nil && !isWorking
    }

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespaces)
    }

    func sendCode() async -> EmailCodeRequest? {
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
