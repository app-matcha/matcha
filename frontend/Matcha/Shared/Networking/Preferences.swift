//
//  Preferences.swift
//  Matcha
//

/// The body of `GET` and `PUT v1/me/preferences`. The app edits only the cravings and the location setting;
/// the `PUT` replaces every field, so the others go back exactly as the server sent them.
nonisolated struct Preferences: Codable, Sendable {
    let cravings: [String]
    let dietary: [String]
    let priceLevels: [Int]
    let notificationsEnabled: Bool
    let useLocation: Bool

    /// These preferences with the cravings replaced.
    func replacing(cravings: [String]) -> Self {
        Self(
            cravings: cravings,
            dietary: dietary,
            priceLevels: priceLevels,
            notificationsEnabled: notificationsEnabled,
            useLocation: useLocation,
        )
    }

    /// These preferences with the location setting replaced.
    func replacing(useLocation: Bool) -> Self {
        Self(
            cravings: cravings,
            dietary: dietary,
            priceLevels: priceLevels,
            notificationsEnabled: notificationsEnabled,
            useLocation: useLocation,
        )
    }
}
