//
//  RestaurantCache.swift
//  Matcha
//

/// The places the server sent on cards, so a restaurant's page shows its card at once while the full place loads.
/// `AppServices` makes one, shared by the services that receive cards.
final class RestaurantCache {
    private var restaurants: [Restaurant.ID: Restaurant] = [:]

    /// Keeps the first copy: a card never replaces a place already known.
    func remember(_ restaurant: Restaurant) {
        if restaurants[restaurant.id] == nil {
            restaurants[restaurant.id] = restaurant
        }
    }

    /// A place's page knows more than any card, so it replaces the copy kept.
    func update(_ restaurant: Restaurant) {
        restaurants[restaurant.id] = restaurant
    }

    subscript(id: Restaurant.ID) -> Restaurant? {
        restaurants[id]
    }
}
