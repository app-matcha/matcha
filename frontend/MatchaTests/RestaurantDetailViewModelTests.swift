//
//  RestaurantDetailViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct RestaurantDetailViewModelTests {
    private let restaurants = SampleRestaurantService(scenario: .normal, delay: .zero)

    @Test func placeKnownFromItsCardShowsAtOnce() {
        let viewModel = RestaurantDetailViewModel(
            route: RestaurantRoute(restaurantID: "forno-da-graca"),
            restaurants: restaurants
        )

        #expect(viewModel.restaurant?.id == "forno-da-graca")
        #expect(!viewModel.isLoading)
        #expect(!viewModel.isBookingPresented)
    }

    @Test func startsBookingWhenRouteAsks() {
        let viewModel = RestaurantDetailViewModel(
            route: RestaurantRoute(restaurantID: "forno-da-graca", startsBooking: true),
            restaurants: restaurants
        )

        #expect(viewModel.isBookingPresented)
    }

    @Test func failedLoadStopsLoadingAndCanRetry() async {
        let server = StubServer()
        server.problem("GET /v1/restaurants/nowhere", status: 503)
        server.respond("GET /v1/restaurants/nowhere", json: Fixture.detail("nowhere", name: "Found"))
        let live = LiveRestaurantService(api: .stub(server), cache: RestaurantCache())
        let viewModel = RestaurantDetailViewModel(route: RestaurantRoute(restaurantID: "nowhere"), restaurants: live)
        #expect(viewModel.isLoading)

        await viewModel.load()
        #expect(viewModel.restaurant == nil)
        #expect(!viewModel.isLoading)

        await viewModel.retry()
        #expect(viewModel.restaurant?.name == "Found")
    }
}
