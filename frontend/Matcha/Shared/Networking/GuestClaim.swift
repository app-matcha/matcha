//
//  GuestClaim.swift
//  Matcha
//

/// The body of `POST v1/me/claim-guest`.
nonisolated struct GuestClaim: Encodable, Sendable {
    let guestToken: String
}
