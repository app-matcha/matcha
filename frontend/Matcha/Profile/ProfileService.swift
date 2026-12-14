//
//  ProfileService.swift
//  Matcha
//

import Foundation

final class ProfileService {
    private static var sample = UserProfile(
        name: "Joana Martins",
        username: "@joana.eats",
        memberSinceYear: 2025,
        liked: 48,
        saved: 12,
        reviews: 7,
        tasteShares: [
            TasteShare(label: String(localized: FoodCategory.pizza.title), percent: 32),
            TasteShare(label: String(localized: FoodCategory.ramen.title), percent: 18),
            TasteShare(label: String(localized: FoodCategory.seafood.title), percent: 14)
        ]
    )

    private static let blank = UserProfile(
        name: "", username: "", memberSinceYear: 0, liked: 0, saved: 0, reviews: 0, tasteShares: []
    )

    private static var remote: UserProfile?

    private let delay: Duration
    private let api: APIClient
    private let usesBackend: Bool

    init(delay: Duration = .milliseconds(400), api: APIClient = .init(), usesBackend: Bool = Constants.usesBackend) {
        self.delay = delay
        self.api = api
        self.usesBackend = usesBackend
    }

    func profile() -> UserProfile {
        usesBackend ? Self.remote ?? Self.blank : Self.sample
    }

    func refresh() async throws -> UserProfile {
        guard usesBackend else { return Self.sample }
        let response: MeResponse = try await api.request("GET", "v1/me")
        Self.remote = response.profile
        return response.profile
    }

    func update(name: String, username: String) async throws -> UserProfile {
        guard usesBackend else {
            try await Task.sleep(for: delay)
            Self.sample.name = name
            Self.sample.username = username
            return Self.sample
        }
        let changes = ["name": name, "username": String(username.trimmingPrefix("@"))]
        let response: MeResponse = try await api.request("PATCH", "v1/me", body: changes)
        Self.remote = response.profile
        return response.profile
    }

    func sync(cravings: [String]) async {
        await updatePreferences { $0.cravings = cravings }
    }

    func sync(notificationsEnabled: Bool, useLocation: Bool) async {
        await updatePreferences {
            $0.notificationsEnabled = notificationsEnabled
            $0.useLocation = useLocation
        }
    }

    /// The API replaces all preferences at once, so this reads them, changes some and writes them all back.
    private func updatePreferences(_ change: (inout Preferences) -> Void) async {
        guard usesBackend else { return }
        // NOTE: if the read fails, writing would wipe the choices it couldn't read, so nothing is sent.
        let current: Preferences? = try? await api.request("GET", "v1/me/preferences")
        guard var preferences = current else { return }
        change(&preferences)
        try? await api.request("PUT", "v1/me/preferences", body: preferences)
    }

    func sync(name: String) async {
        guard usesBackend else { return }
        if let response: MeResponse = try? await api.request("PATCH", "v1/me", body: ["name": name]) {
            Self.remote = response.profile
        }
    }
}
