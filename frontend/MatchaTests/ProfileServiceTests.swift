//
//  ProfileServiceTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct ProfileServiceTests {
    private let service = ProfileService(delay: .zero, usesBackend: false)

    // NOTE: the profile is shared session state, so tests that edit it keep the name and restore the rest.
    @Test func sampleProfileIsJoana() {
        let profile = service.profile()
        #expect(profile.name == "Joana Martins")
        #expect(profile.memberSinceYear == 2025)
        #expect(profile.liked == 48)
        #expect(profile.saved == 12)
        #expect(profile.reviews == 7)
        #expect(profile.tasteShares.map(\.0) == [.pizza, .ramen, .seafood])
    }

    @Test func updateIsReturnedByNextRead() async throws {
        _ = try await service.update(name: "Joana Martins", username: "@joana.cooks", homeAreaID: "alfama")
        let updated = service.profile()
        _ = try await service.update(name: "Joana Martins", username: "@joana.eats", homeAreaID: "principe-real")
        #expect(updated.username == "@joana.cooks")
        #expect(updated.homeAreaID == "alfama")
    }
}
