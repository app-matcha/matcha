//
//  Preferences.swift
//  Matcha
//

/// The body of `GET` and `PUT v1/me/preferences`.
nonisolated struct Preferences: Codable, Sendable {
    var cravings: [String]
    var dietary: [String]
    var priceLevels: [Int]
    var notificationsEnabled: Bool
    var useLocation: Bool
}
