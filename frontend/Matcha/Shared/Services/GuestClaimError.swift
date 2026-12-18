//
//  GuestClaimError.swift
//  Matcha
//

/// The sign-in worked, but the guest's likes, saves and preferences couldn't be moved to the account.
nonisolated struct GuestClaimError: Error {
    let underlying: any Error
}
