//
//  RestaurantDetailViewModel.swift
//  Matcha
//

import Foundation

@MainActor
@Observable
final class RestaurantDetailViewModel {
    let restaurant: Restaurant?
    let nextSlot: TimeSlot?
    var isBookingPresented: Bool
    var confirmedBooking: Booking?

    init(route: RestaurantRoute, restaurants: RestaurantService = .init(), bookings: BookingService = .init()) {
        restaurant = restaurants.restaurant(id: route.restaurantID)
        nextSlot = bookings.nextAvailableSlot(restaurantID: route.restaurantID)
        isBookingPresented = route.startsBooking
    }
}
