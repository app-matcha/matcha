//
//  LiveRestaurantService.swift
//  Matcha
//

import CoreLocation

final class LiveRestaurantService: RestaurantService {
    private let api: APIClient
    private let cache: RestaurantCache

    init(api: APIClient, cache: RestaurantCache) {
        self.api = api
        self.cache = cache
    }

    private static let batchSize = 20

    func deck(areaID: Area.ID, near: CLLocationCoordinate2D?) async throws -> Deck {
        let response = try await api.fetch(API.deck(areaID: areaID, near: near, limit: Self.batchSize))
        return Deck(
            id: response.deckId,
            restaurants: response.cards.map { remember($0.restaurant) },
            isOffline: false,
            hasMore: response.cards.count >= Self.batchSize
        )
    }

    func restaurant(id: Restaurant.ID) -> Restaurant? {
        cache[id]
    }

    func detail(id: Restaurant.ID) async throws -> Restaurant {
        let restaurant = try await api.fetch(API.restaurant(id: id)).restaurant
        cache.update(restaurant)
        return restaurant
    }

    func restaurants(ids: [Restaurant.ID]) async throws -> [Restaurant] {
        var restaurants: [Restaurant] = []
        for id in ids {
            if let cached = cache[id] {
                restaurants.append(cached)
                continue
            }
            do {
                restaurants.append(try await detail(id: id))
            } catch let problem as APIProblem where problem.status == 404 {
                continue
            }
        }
        return restaurants
    }

    func savedIDs() async throws -> [Restaurant.ID] {
        try await api.fetch(API.saved()).map { remember($0.restaurant).id }
    }

    func areas(near: CLLocationCoordinate2D?) async throws -> [Area] {
        try await api.fetch(API.areas(near: near)).map(\.area)
    }

    private func remember(_ restaurant: Restaurant) -> Restaurant {
        cache.remember(restaurant)
        return restaurant
    }
}
