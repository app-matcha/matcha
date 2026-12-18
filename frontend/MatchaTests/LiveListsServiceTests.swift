//
//  LiveListsServiceTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct LiveListsServiceTests {
    private let server = StubServer()
    private let cache = RestaurantCache()
    private let service: LiveListsService

    init() {
        service = LiveListsService(api: .stub(server), cache: cache)
    }

    @Test func featuredListComesFirst() async throws {
        server.respond(
            "GET /v1/lists",
            json: #"[{"slug":"tagged","featured":false},{"slug":"top-5","featured":true}]"#
        )
        server.respond("GET /v1/lists/top-5", json: Self.list("top-5", kind: "ranked", restaurant: "r1"))
        server.respond("GET /v1/lists/tagged", json: Self.list("tagged", kind: "tagged", restaurant: "r2"))

        let lists = try await service.lists()

        #expect(lists.map(\.id) == ["top-5", "tagged"])
        #expect(lists.first?.kind == .ranked)
        #expect(cache["r2"] != nil)
        #expect(try #require(server.requests("GET /v1/lists").first).query == ["city": "lisbon"])
    }

    @Test func listOfAnUnknownKindIsADecodingError() async throws {
        server.respond("GET /v1/lists", json: #"[{"slug":"odd","featured":true}]"#)
        server.respond("GET /v1/lists/odd", json: Self.list("odd", kind: "mystery", restaurant: "r1"))

        await #expect(throws: DecodingError.self) {
            try await service.lists()
        }
    }

    @Test func shortQueryFindsNothingWithoutAsking() async throws {
        let places = try await service.search("a", near: nil)

        #expect(places.isEmpty)
        #expect(server.routesCalled.isEmpty)
    }

    @Test func searchSendsTheQuery() async throws {
        server.respond("GET /v1/search", json: "[\(Fixture.card("r1", name: "Ramen Koi"))]")

        let places = try await service.search("ramen", near: nil)

        #expect(places.map(\.name) == ["Ramen Koi"])
        #expect(try #require(server.requests("GET /v1/search").first).query == ["q": "ramen"])
    }

    @Test func shelvesFailWithTheServersProblem() async throws {
        server.problem("GET /v1/explore", status: 500)

        let problem = try await #require(throws: APIProblem.self) {
            try await service.shelves(near: nil)
        }

        #expect(problem.status == 500)
    }

    private static func list(_ slug: String, kind: String, restaurant: String) -> String {
        """
        {"slug":"\(slug)","title":"\(slug)","kind":"\(kind)","items":[
          {"position":1,"blurb":"","layout":"lead","photo_urls":[],"restaurant":\(Fixture.card(restaurant))}
        ]}
        """
    }
}
