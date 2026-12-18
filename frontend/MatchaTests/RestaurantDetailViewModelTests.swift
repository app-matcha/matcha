//
//  RestaurantDetailViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct RestaurantDetailViewModelTests {
    private func makeViewModel(_ route: RestaurantRoute) -> RestaurantDetailViewModel {
        RestaurantDetailViewModel(
            route: route,
            restaurants: RestaurantService(scenario: .normal, delay: .zero)
        )
    }

    @Test func loadsSampleRestaurant() {
        let viewModel = makeViewModel(RestaurantRoute(restaurantID: "forno-da-graca"))
        #expect(viewModel.restaurant?.id == "forno-da-graca")
        #expect(!viewModel.isBookingPresented)
    }

    @Test func startsBookingWhenRouteAsks() {
        let viewModel = makeViewModel(RestaurantRoute(restaurantID: "forno-da-graca", startsBooking: true))
        #expect(viewModel.isBookingPresented)
    }

    @Test func unknownIDHasNoRestaurant() {
        #expect(makeViewModel(RestaurantRoute(restaurantID: "nowhere")).restaurant == nil)
    }

    @Test func failedLoadStopsLoadingAndCanRetry() async {
        let failing = RestaurantService(api: APIClient(baseURL: ""), usesBackend: true)
        let viewModel = RestaurantDetailViewModel(route: RestaurantRoute(restaurantID: "nowhere"), restaurants: failing)
        #expect(viewModel.isLoading)

        await viewModel.load()
        #expect(viewModel.restaurant == nil)
        #expect(!viewModel.isLoading)

        await viewModel.retry()
        #expect(viewModel.restaurant == nil)
        #expect(!viewModel.isLoading)
    }

}
