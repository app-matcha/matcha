//
//  Booking.swift
//  Matcha
//

import Foundation

nonisolated struct Booking: Identifiable, Hashable, Sendable {
    let id: UUID
    let restaurantID: Restaurant.ID
    var date: Date
    var people: Int
}
