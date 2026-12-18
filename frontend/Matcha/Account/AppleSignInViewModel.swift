//
//  AppleSignInViewModel.swift
//  Matcha
//

import AuthenticationServices
import CryptoKit
import Foundation
import OSLog
import Observation
import SwiftUI

@MainActor
@Observable
final class AppleSignInViewModel {
    private(set) var isWorking = false
    private(set) var error: LocalizedStringResource?

    /// Supabase gets the raw nonce and Apple its SHA-256, so a stolen ID token can't be replayed.
    private var nonce = ""
    private let auth: any Authenticator
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "account")

    init(auth: any Authenticator) {
        self.auth = auth
    }

    func prepare(_ request: ASAuthorizationAppleIDRequest) {
        nonce = UUID().uuidString
        request.requestedScopes = [.email]
        request.nonce = SHA256.hash(data: Data(nonce.utf8))
            .map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }
            .joined()
    }

    /// Returns true once the guest is linked to Apple or signed into the Apple account.
    func complete(_ result: Result<ASAuthorization, any Error>) async -> Bool {
        error = nil
        switch result {
        case .failure(let failure):
            if (failure as? ASAuthorizationError)?.code != .canceled { showError() }
            return false
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                let tokenData = credential.identityToken,
                let idToken = String(data: tokenData, encoding: .utf8)
            else {
                showError()
                return false
            }
            isWorking = true
            defer { isWorking = false }
            do {
                try await auth.continueWithApple(idToken: idToken, nonce: nonce)
                return true
            } catch let error as GuestClaimError {
                // NOTE: the person is signed in; only what they did as a guest stayed behind, so they carry on.
                logger.error(
                    "Signed in, but the guest's history wasn't moved: \(error.underlying.localizedDescription)")
                return true
            } catch {
                showError()
                return false
            }
        }
    }

    /// A fresh single-use code for `Authenticator.deleteAccount(authorizeWithApple:)`. Throws
    /// `ASAuthorizationError.canceled` when the person dismisses Apple's sheet.
    static func authorizationCode(using controller: AuthorizationController) async throws -> String {
        let result = try await controller.performRequests([ASAuthorizationAppleIDProvider().createRequest()])
        guard case .appleID(let credential) = result,
            let codeData = credential.authorizationCode,
            let code = String(data: codeData, encoding: .utf8)
        else {
            throw ASAuthorizationError(.failed)
        }
        return code
    }

    private func showError() {
        error = LocalizedStringResource(
            "Couldn’t continue with Apple. Try again.",
            comment: "Account: error under the Continue with Apple button"
        )
    }
}
