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
            restaurants: RestaurantService(scenario: .normal, delay: .zero),
            bookings: BookingService(scenario: .normal, delay: .zero)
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

    @Test func nextSlotIsTonight2030() {
        let slot = makeViewModel(RestaurantRoute(restaurantID: "forno-da-graca")).nextSlot
        #expect(slot?.id == DateComponents(hour: 20, minute: 30))
        #expect(slot?.isAvailable == true)
    }
}
