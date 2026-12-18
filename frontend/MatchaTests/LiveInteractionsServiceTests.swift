//
//  LiveInteractionsServiceTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct LiveInteractionsServiceTests {
    private let server = StubServer()
    private let service: LiveInteractionsService

    init() {
        service = LiveInteractionsService(api: .stub(server))
    }

    @Test func swipeIsSentAsABatchInSnakeCase() async throws {
        server.respond("POST /v1/swipes", json: "", status: 204)
        let swipe = SwipeRecord(
            id: UUID(),
            restaurantId: "r1",
            deckId: nil,
            position: 3,
            action: .save,
            clientTs: Date(timeIntervalSince1970: 1_797_000_000)
        )

        try await service.record(swipe)

        let body = try #require(server.requests("POST /v1/swipes").first).json()
        let sent = try #require((body["swipes"] as? [[String: Any]])?.first)
        #expect(sent["restaurant_id"] as? String == "r1")
        #expect(sent["action"] as? String == "save")
        #expect(sent["client_ts"] as? String == "2026-12-11T14:40:00Z")
        #expect(sent["deck_id"] == nil)
    }

    @Test func undoNamesTheSwipeInLowercase() async throws {
        let id = try #require(UUID(uuidString: "5F0C2B3E-2A8D-4D2B-9A57-1C1F2A3B4C5D"))
        server.respond("DELETE /v1/swipes/5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d", json: "", status: 204)

        try await service.undo(swipeID: id)

        #expect(server.routesCalled == ["DELETE /v1/swipes/5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d"])
    }

    @Test func saveAndUnsaveUseTheSavedResource() async throws {
        server.respond("PUT /v1/me/saved/r1", json: "", status: 204)
        server.respond("DELETE /v1/me/saved/r1", json: "", status: 204)

        try await service.save("r1")
        try await service.unsave("r1")

        #expect(server.routesCalled == ["PUT /v1/me/saved/r1", "DELETE /v1/me/saved/r1"])
    }

    @Test func refusedRejectIsAPermanentProblem() async throws {
        server.problem("POST /v1/recommendations/r1/reject", status: 422, code: "invalid_request")

        let problem = try await #require(throws: APIProblem.self) {
            try await service.reject("r1")
        }

        #expect(problem.code == .invalidRequest)
        #expect(problem.isPermanent)
    }
}
