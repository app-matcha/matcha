//
//  ProfileService.swift
//  Matcha
//

/// Simulated profile store. Edits live in memory for the session, shared by every instance.
final class ProfileService {
    private static var current = UserProfile(
        name: "Joana Martins",
        username: "@joana.eats",
        homeAreaID: "principe-real",
        memberSinceYear: 2025,
        liked: 48,
        saved: 12,
        reviews: 7,
        tasteShares: [(.pizza, 32), (.ramen, 18), (.seafood, 14)]
    )

    private let delay: Duration

    init(delay: Duration = .milliseconds(400)) {
        self.delay = delay
    }

    func profile() -> UserProfile {
        Self.current
    }

    func update(name: String, username: String, homeAreaID: Area.ID) async throws -> UserProfile {
        try await Task.sleep(for: delay)
        Self.current.name = name
        Self.current.username = username
        Self.current.homeAreaID = homeAreaID
        return Self.current
    }
}
