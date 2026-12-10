//
//  RestaurantDetailViewModel.swift
//  Matcha
//

import Foundation

@MainActor
@Observable
final class RestaurantDetailViewModel {
    let restaurant: Restaurant?
    var isBookingPresented: Bool

    init(route: RestaurantRoute, restaurants: RestaurantService = .init()) {
        restaurant = restaurants.restaurant(id: route.restaurantID)
        isBookingPresented = route.startsBooking
    }
}
