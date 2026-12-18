//
//  AccountDeletion.swift
//  Matcha
//

/// The body of `DELETE v1/me`: always a JSON object, with the Apple code only for an account linked to Apple.
nonisolated struct AccountDeletion: Encodable, Sendable {
    let appleAuthorizationCode: String?
}
