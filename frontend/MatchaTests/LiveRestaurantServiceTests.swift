//
//  LiveRestaurantServiceTests.swift
//  MatchaTests
//

import CoreLocation
import Foundation
import Testing

@testable import Matcha

@MainActor
struct LiveRestaurantServiceTests {
    private let server = StubServer()
    private let service: LiveRestaurantService

    init() {
        service = LiveRestaurantService(api: .stub(server), cache: RestaurantCache())
    }

    @Test func deckKeepsTheServersOrderAndRemembersEachCard() async throws {
        server.respond("GET /v1/deck", json: Fixture.deck(["r1", "r2"]))

        let deck = try await service.deck(areaID: "alfama", near: nil)

        #expect(deck.id == UUID(uuidString: "5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d"))
        #expect(deck.restaurants.map(\.id) == ["r1", "r2"])
        #expect(!deck.hasMore)
        #expect(service.restaurant(id: "r2")?.name == "Tasca")
    }

    @Test func fullBatchMeansTheDeckHasMore() async throws {
        server.respond("GET /v1/deck", json: Fixture.deck((1...20).map { "r\($0)" }))

        let deck = try await service.deck(areaID: "alfama", near: nil)

        #expect(deck.hasMore)
    }

    @Test func deckFailureIsTheServersProblem() async throws {
        server.problem("GET /v1/deck", status: 503)

        let problem = try await #require(throws: APIProblem.self) {
            try await service.deck(areaID: "alfama", near: nil)
        }

        #expect(problem.status == 503)
    }

    @Test func detailCarriesWhatOnlyThePageHas() async throws {
        let extra = #","address":"Rua da Graça 1","phone":"+351210000000","price_range":"€10–15""#
        server.respond("GET /v1/restaurants/r1", json: Fixture.detail("r1", extra: extra))

        let restaurant = try await service.detail(id: "r1")

        #expect(restaurant.address == "Rua da Graça 1")
        #expect(restaurant.priceRange == "€10–15")
        #expect(service.restaurant(id: "r1")?.phone == "+351210000000")
    }

    @Test func pageReplacesTheCardKeptFromTheDeck() async throws {
        server.respond("GET /v1/deck", json: Fixture.deck(["r1"]))
        server.respond("GET /v1/restaurants/r1", json: Fixture.detail("r1", extra: #","address":"Rua 1""#))

        _ = try await service.deck(areaID: "alfama", near: nil)
        _ = try await service.detail(id: "r1")

        #expect(service.restaurant(id: "r1")?.address == "Rua 1")
    }

    @Test func restaurantsLeaveOutPlacesThatAreGone() async throws {
        server.respond("GET /v1/restaurants/r1", json: Fixture.detail("r1"))
        server.problem("GET /v1/restaurants/gone", status: 404)
        server.respond("GET /v1/restaurants/r3", json: Fixture.detail("r3"))

        let restaurants = try await service.restaurants(ids: ["r1", "gone", "r3"])

        #expect(restaurants.map(\.id) == ["r1", "r3"])
    }

    @Test func restaurantsFailWhenAPlaceFailsForAnotherReason() async throws {
        server.respond("GET /v1/restaurants/r1", json: Fixture.detail("r1"))
        server.problem("GET /v1/restaurants/r2", status: 500)

        let problem = try await #require(throws: APIProblem.self) {
            try await service.restaurants(ids: ["r1", "r2"])
        }

        #expect(problem.status == 500)
    }

    @Test func savedIDsAreNewestFirst() async throws {
        server.respond("GET /v1/me/saved", json: "[\(Fixture.card("r2")),\(Fixture.card("r1"))]")

        let ids = try await service.savedIDs()

        #expect(ids == ["r2", "r1"])
        #expect(service.restaurant(id: "r1") != nil)
    }

    @Test func areasNearAPointSendItsCoordinates() async throws {
        server.respond(
            "GET /v1/areas",
            json: #"[{"id":"alfama","name":"Alfama","place_count":12,"distance_m":300}]"#
        )

        let areas = try await service.areas(near: .init(latitude: 38.71, longitude: -9.13))

        #expect(areas.map(\.name) == ["Alfama"])
        #expect(areas.first?.placeCount == 12)
        let query = try #require(server.requests("GET /v1/areas").first).query
        #expect(query["lat"] == "38.71")
        #expect(query["lng"] == "-9.13")
    }
}
