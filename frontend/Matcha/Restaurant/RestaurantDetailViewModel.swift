//
//  RestaurantDetailViewModel.swift
//  Matcha
//

import Foundation
import OSLog

@MainActor
@Observable
final class RestaurantDetailViewModel {
    private(set) var restaurant: Restaurant?
    private(set) var isLoading = false
    var isBookingPresented: Bool

    private let restaurantID: Restaurant.ID
    private let service: any RestaurantService
    private var hasLoaded = false
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "restaurant")

    init(route: RestaurantRoute, restaurants: any RestaurantService) {
        restaurantID = route.restaurantID
        service = restaurants
        let cached = restaurants.restaurant(id: route.restaurantID)
        restaurant = cached
        isLoading = cached == nil
        isBookingPresented = route.startsBooking
    }

    func load() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        isLoading = true
        do {
            restaurant = try await service.detail(id: restaurantID)
        } catch {
            // NOTE: a place known from its card stays on screen; one that isn't shows the error with Try Again.
            logger.warning("Couldn’t load restaurant \(self.restaurantID): \(error.localizedDescription)")
            hasLoaded = false
        }
        isLoading = false
    }

    func retry() async {
        hasLoaded = false
        await load()
    }
}
