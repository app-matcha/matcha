//
//  RestaurantService.swift
//  Matcha
//

import CoreLocation

/// The deck, restaurant pages, saved places and areas. `LiveRestaurantService` asks the backend.
protocol RestaurantService: AnyObject {
    /// The next batch of the deck. The server leaves out what the user already swiped, so asking again continues it.
    func deck(areaID: Area.ID, near: CLLocationCoordinate2D?) async throws -> Deck
    /// The place as far as it is known without asking the server, such as from a card.
    func restaurant(id: Restaurant.ID) -> Restaurant?
    func detail(id: Restaurant.ID) async throws -> Restaurant
    /// The known restaurants in the order of `ids`, leaving out places that no longer exist.
    /// Throws when any other place fails to load, so a caller never mistakes a failure for fewer places.
    func restaurants(ids: [Restaurant.ID]) async throws -> [Restaurant]
    /// The saved places, newest first.
    func savedIDs() async throws -> [Restaurant.ID]
    func areas(near: CLLocationCoordinate2D?) async throws -> [Area]
}
