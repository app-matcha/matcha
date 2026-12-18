//
//  LiveProfileServiceTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct LiveProfileServiceTests {
    private let server = StubServer()
    private let service: LiveProfileService

    init() {
        service = LiveProfileService(api: .stub(server))
    }

    @Test func refreshBecomesTheProfile() async throws {
        server.respond(
            "GET /v1/me",
            json: """
                {"name":"Rita","username":"rita.eats","member_since":"2026-12-10",
                 "stats":{"liked":3,"saved":2,"reviews":1},"taste_shares":[{"category":"Ramen","percent":60}]}
                """
        )

        let profile = try await service.refresh()

        #expect(profile.name == "Rita")
        #expect(profile.memberSinceYear == 2026)
        #expect(profile.tasteShares == [TasteShare(label: "Ramen", percent: 60)])
        #expect(service.profile().username == "rita.eats")
    }

    @Test func updateDropsTheAtSign() async throws {
        server.respond("PATCH /v1/me", json: #"{"name":"Rita","username":"rita.eats","taste_shares":[]}"#)

        _ = try await service.update(name: "Rita", username: "@rita.eats")

        let body = try #require(server.requests("PATCH /v1/me").first).json()
        #expect(body["username"] as? String == "rita.eats")
    }

    @Test func cravingsReplaceThePreferencesTheyWereReadWith() async throws {
        server.respond(
            "GET /v1/me/preferences",
            json: """
                {"cravings":["sushi"],"dietary":[],"price_levels":[2],"notifications_enabled":false,
                 "use_location":true}
                """
        )
        server.respond("PUT /v1/me/preferences", json: "", status: 204)

        try await service.syncCravings(["ramen", "pizza"])

        let body = try #require(server.requests("PUT /v1/me/preferences").first).json()
        #expect(body["cravings"] as? [String] == ["ramen", "pizza"])
        #expect(body["use_location"] as? Bool == true)
        #expect(body["price_levels"] as? [Int] == [2])
    }

    @Test func failedReadWritesNothing() async throws {
        server.problem("GET /v1/me/preferences", status: 500)

        let problem = try await #require(throws: APIProblem.self) {
            try await service.syncUseLocation(false)
        }

        #expect(problem.status == 500)
        #expect(server.requests("PUT /v1/me/preferences").isEmpty)
    }
}
