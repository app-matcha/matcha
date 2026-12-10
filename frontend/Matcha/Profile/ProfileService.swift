//
//  ProfileService.swift
//  Matcha
//

final class ProfileService {
    private static let sample = UserProfile(
        name: "Joana Martins",
        username: "@joana.eats",
        homeAreaID: "principe-real",
        memberSinceYear: 2025,
        liked: 48,
        saved: 12,
        reviews: 7,
        tasteShares: [(.pizza, 32), (.ramen, 18), (.seafood, 14)]
    )

    private static let blank = UserProfile(
        name: "", username: "", homeAreaID: "", memberSinceYear: 0, liked: 0, saved: 0, reviews: 0, tasteShares: []
    )

    private static var current = Constants.usesBackend ? blank : sample

    private let delay: Duration
    private let api: APIClient
    private let usesBackend: Bool

    init(delay: Duration = .milliseconds(400), api: APIClient = .init(), usesBackend: Bool = Constants.usesBackend) {
        self.delay = delay
        self.api = api
        self.usesBackend = usesBackend
    }

    func profile() -> UserProfile {
        Self.current
    }

    func refresh() async throws -> UserProfile {
        guard usesBackend else { return Self.current }
        let response: MeResponse = try await api.request("GET", "v1/me")
        Self.current = response.profile
        return Self.current
    }

    func update(name: String, username: String, homeAreaID: Area.ID) async throws -> UserProfile {
        guard usesBackend else {
            try await Task.sleep(for: delay)
            Self.current.name = name
            Self.current.username = username
            Self.current.homeAreaID = homeAreaID
            return Self.current
        }
        let changes = ["name": name, "username": String(username.trimmingPrefix("@")), "home_area_id": homeAreaID]
        let response: MeResponse = try await api.request("PATCH", "v1/me", body: changes)
        Self.current = response.profile
        return Self.current
    }
}
