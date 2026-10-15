//
//  UserProfile.swift
//  Matcha
//

nonisolated struct UserProfile: Sendable {
    var name: String
    var username: String
    var homeAreaID: Area.ID
    let memberSinceYear: Int
    let liked: Int
    let saved: Int
    let reviews: Int
    /// Percent of the user's likes per category, largest first.
    let tasteShares: [(FoodCategory, Int)]
}
