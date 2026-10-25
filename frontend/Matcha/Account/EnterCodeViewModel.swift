//
//  EnterCodeViewModel.swift
//  Matcha
//

import Auth
import Foundation
import Observation

@MainActor
@Observable
final class EnterCodeViewModel {
    static let codeLength = 6
    /// Matches `max_frequency` in supabase/config.toml; Supabase refuses a sooner resend.
    static let resendDelay: Duration = .seconds(30)

    let request: EmailCodeRequest
    var code = "" {
        didSet {
            let digits = String(code.filter(\.isNumber).prefix(Self.codeLength))
            if digits != code { code = digits }
        }
    }
    private(set) var isWorking = false
    private(set) var isWrongCode = false
    private(set) var verifyFailed = false
    private(set) var resendFailed = false
    private(set) var resendAvailableAt: Date

    private let auth: any Authenticator

    init(request: EmailCodeRequest, auth: any Authenticator = AuthService(), now: Date = .now) {
        self.request = request
        self.auth = auth
        resendAvailableAt = now + TimeInterval(Self.resendDelay.components.seconds)
    }

    var isComplete: Bool {
        code.count == Self.codeLength
    }

    func verify() async -> Bool {
        guard isComplete, !isWorking else { return false }
        isWorking = true
        defer { isWorking = false }
        do {
            try await auth.verifyCode(code, for: request)
            return true
        } catch {
            // NOTE: Supabase answers otp_expired for a wrong code too.
            isWrongCode = (error as? AuthError)?.errorCode == .otpExpired
            verifyFailed = !isWrongCode
            return false
        }
    }

    /// Clears the old code only once a new one is on its way.
    func resend(now: Date = .now) async {
        resendFailed = false
        do {
            try await auth.resendCode(for: request)
        } catch {
            resendFailed = true
            return
        }
        code = ""
        isWrongCode = false
        verifyFailed = false
        resendAvailableAt = now + TimeInterval(Self.resendDelay.components.seconds)
    }
}
