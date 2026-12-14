//
//  RestaurantServiceTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct RestaurantServiceTests {
    @Test func restaurantsKeepRequestedOrder() async throws {
        let ids = ["ramen-koi", "forno-da-graca", "unknown", "sardinha-feliz"]
        let restaurants = try await RestaurantService(scenario: .normal, delay: .zero).restaurants(ids: ids)
        #expect(restaurants.map(\.id) == ["ramen-koi", "forno-da-graca", "sardinha-feliz"])
    }
}
