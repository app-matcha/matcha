//
//  UserProfile.swift
//  Matcha
//

nonisolated struct UserProfile: Sendable {
    var name: String
    var username: String
    let memberSinceYear: Int
    let liked: Int
    let saved: Int
    let reviews: Int
    /// Share of the user's liked and saved places per cuisine, largest first.
    let tasteShares: [TasteShare]
}
