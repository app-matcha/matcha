//
//  APIClientTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct APIClientTests {
    private let server = StubServer()
    private let credentials = FakeCredentials()

    private var api: APIClient {
        .stub(server, credentials: credentials)
    }

    @Test func signsTheRequestAndSendsItsQuery() async throws {
        server.respond("GET /v1/deck", json: #"{"deck_id":"5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","cards":[]}"#)

        _ = try await api.fetch(API.deck(areaID: "alfama", near: nil, limit: 20))

        let request = try #require(server.requests("GET /v1/deck").first)
        #expect(request.authorization == "Bearer token")
        #expect(request.query == ["area_id": "alfama", "limit": "20"])
    }

    @Test func sendsTheBodyInSnakeCase() async throws {
        server.respond("PATCH /v1/me", json: #"{"taste_shares":[]}"#)

        _ = try await api.fetch(API.updateMe(MeUpdate(name: "Rita", username: "rita.eats")))

        let body = try #require(server.requests("PATCH /v1/me").first).json()
        #expect(body["name"] as? String == "Rita")
        #expect(body["username"] as? String == "rita.eats")
    }

    @Test func problemCarriesItsStatusAndCode() async throws {
        server.problem("GET /v1/me", status: 403, code: "account_required")

        let problem = try await #require(throws: APIProblem.self) {
            try await api.fetch(API.me())
        }

        #expect(problem.status == 403)
        #expect(problem.code == .accountRequired)
        #expect(problem.isPermanent)
        #expect(credentials.closedCount == 0)
    }

    @Test func closedAccountIsForgotten() async throws {
        server.problem("GET /v1/me", status: 403, code: "account_closed")

        let problem = try await #require(throws: APIProblem.self) {
            try await api.fetch(API.me())
        }

        #expect(problem.code == .accountClosed)
        #expect(credentials.closedCount == 1)
    }

    @Test func errorPageWithoutJSONGivesTheStatusAlone() async throws {
        server.respond("GET /v1/me", status: 502, body: "<html>Bad Gateway</html>", contentType: "text/html")

        let problem = try await #require(throws: APIProblem.self) {
            try await api.fetch(API.me())
        }

        #expect(problem.status == 502)
        #expect(problem.code == nil)
        #expect(!problem.isPermanent)
    }

    @Test func bodyOfTheWrongShapeIsADecodingError() async throws {
        server.respond("GET /v1/me", json: #"{"taste_shares":"none"}"#)

        await #expect(throws: DecodingError.self) {
            try await api.fetch(API.me())
        }
    }

    @Test func lostConnectionIsAURLError() async throws {
        server.fail("GET /v1/me", with: .notConnectedToInternet)

        let error = try await #require(throws: URLError.self) {
            try await api.fetch(API.me())
        }

        #expect(error.code == .notConnectedToInternet)
    }

    @Test func noTokenSendsNothing() async throws {
        credentials.error = URLError(.userAuthenticationRequired)

        let error = try await #require(throws: URLError.self) {
            try await api.send(API.save("r1"))
        }

        #expect(error.code == .userAuthenticationRequired)
        #expect(server.routesCalled.isEmpty)
    }
}
