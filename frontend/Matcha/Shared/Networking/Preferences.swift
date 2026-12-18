//
//  Preferences.swift
//  Matcha
//

/// The body of `GET` and `PUT v1/me/preferences`.
nonisolated struct Preferences: Codable, Sendable {
    var cravings: [String]
    // swiftlint:disable:next unused_declaration
    var dietary: [String]  // Not edited in the app; decoded only so the PUT sends it back unchanged.
    // swiftlint:disable:next unused_declaration
    var priceLevels: [Int]  // Not edited in the app; decoded only so the PUT sends it back unchanged.
    // swiftlint:disable:next unused_declaration
    var notificationsEnabled: Bool  // Not edited in the app; decoded only so the PUT sends it back unchanged.
    var useLocation: Bool
}
