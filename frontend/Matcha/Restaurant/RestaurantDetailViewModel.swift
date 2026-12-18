//
//  RestaurantDetailViewModel.swift
//  Matcha
//

import Foundation

@MainActor
@Observable
final class RestaurantDetailViewModel {
    private(set) var restaurant: Restaurant?
    private(set) var isLoading = false
    var isBookingPresented: Bool

    private let restaurantID: Restaurant.ID
    private let service: RestaurantService
    private var hasLoaded = false

    init(route: RestaurantRoute, restaurants: RestaurantService = .init()) {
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
            if let loaded = try await service.detail(id: restaurantID) { restaurant = loaded }
        } catch {
            hasLoaded = false
        }
        isLoading = false
    }

    func retry() async {
        hasLoaded = false
        await load()
    }
}
