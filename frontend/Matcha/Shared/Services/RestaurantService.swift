//
//  RestaurantService.swift
//  Matcha
//

import CoreLocation
import Foundation

final class RestaurantService {
    private static var loaded: [Restaurant.ID: Restaurant] = [:]

    private let scenario: SampleScenario
    private let delay: Duration
    private let api: APIClient
    private let usesBackend: Bool
    private static let batchSize = 20
    private var hasFailedDeck = false
    private var hasDealtFirstBatch = false
    private var hasFailedSavedIDs = false
    private var hasFailedSavedPlaces = false

    init(
        scenario: SampleScenario = .current,
        delay: Duration = .milliseconds(600),
        api: APIClient = .init(),
        usesBackend: Bool = Constants.usesBackend
    ) {
        self.scenario = scenario
        self.delay = delay
        self.api = api
        self.usesBackend = usesBackend
    }

    /// The next batch of the deck. The server leaves out what the user already swiped, so asking again continues it.
    func deck(areaID: Area.ID, near: CLLocationCoordinate2D? = nil) async throws -> Deck {
        if usesBackend {
            let place =
                near.map { location in
                    [
                        URLQueryItem(name: "lat", value: String(location.latitude)),
                        URLQueryItem(name: "lng", value: String(location.longitude)),
                    ]
                } ?? [URLQueryItem(name: "area_id", value: areaID)]
            let response: DeckResponse = try await api.request(
                "GET",
                "v1/deck",
                query: place + [URLQueryItem(name: "limit", value: String(Self.batchSize))]
            )
            let restaurants = response.cards.map { remember($0.restaurant) }
            return Deck(
                id: response.deckId,
                restaurants: restaurants,
                isOffline: false,
                hasMore: response.cards.count >= Self.batchSize
            )
        }
        try await Task.sleep(for: delay)
        switch scenario {
        case .homeLoading:
            try await suspendUntilCancelled()
        case .homeError where !hasFailedDeck:
            hasFailedDeck = true
            throw SampleError.unavailable
        case .homeEmpty:
            return Deck(restaurants: [], isOffline: false)
        case .homeOffline:
            return Deck(restaurants: SampleData.savedRestaurantIDs.compactMap(restaurant(id:)), isOffline: true)
        case .homeRefill where !hasDealtFirstBatch:
            hasDealtFirstBatch = true
            return Deck(restaurants: Array(SampleData.restaurants.prefix(3)), isOffline: false, hasMore: true)
        case .homeRefill:
            return Deck(restaurants: Array(SampleData.restaurants.dropFirst(3)), isOffline: false)
        default:
            return Deck(restaurants: SampleData.restaurants, isOffline: false)
        }
    }

    func restaurant(id: Restaurant.ID) -> Restaurant? {
        guard !usesBackend else { return Self.loaded[id] }
        return SampleData.restaurants.first { $0.id == id } ?? SampleData.listRestaurants.first { $0.id == id }
    }

    func detail(id: Restaurant.ID) async throws -> Restaurant? {
        guard usesBackend else { return restaurant(id: id) }
        let response: RestaurantResponse = try await api.request("GET", "v1/restaurants/\(id)")
        return remember(response.restaurant)
    }

    /// Returns the known restaurants in the order of `ids`, leaving out places that no longer exist.
    /// Throws when any other place fails to load, so a caller never mistakes a failure for fewer places.
    func restaurants(ids: [Restaurant.ID]) async throws -> [Restaurant] {
        if usesBackend {
            var restaurants: [Restaurant] = []
            for id in ids {
                if let cached = restaurant(id: id) {
                    restaurants.append(cached)
                    continue
                }
                do {
                    if let loaded = try await detail(id: id) { restaurants.append(loaded) }
                } catch let problem as APIProblem where problem.status == 404 {
                    continue
                }
            }
            return restaurants
        }
        try await Task.sleep(for: delay)
        switch scenario {
        case .savedLoading:
            try await suspendUntilCancelled()
        case .savedError where !hasFailedSavedPlaces:
            hasFailedSavedPlaces = true
            throw SampleError.unavailable
        default:
            return ids.compactMap(restaurant(id:))
        }
    }

    /// The saved places, newest first, or nil without the backend (not an empty list).
    func savedIDs() async throws -> [Restaurant.ID]? {  // swiftlint:disable:this discouraged_optional_collection
        guard usesBackend else {
            if scenario == .savedError, !hasFailedSavedIDs {
                hasFailedSavedIDs = true
                throw SampleError.unavailable
            }
            return nil
        }
        let response: [RestaurantResponse] = try await api.request("GET", "v1/me/saved")
        return response.map { remember($0.restaurant).id }
    }

    func areas(near: CLLocationCoordinate2D? = nil) async throws -> [Area] {
        guard usesBackend else { return SampleData.areas }
        let query =
            near.map { location in
                [
                    URLQueryItem(name: "lat", value: String(location.latitude)),
                    URLQueryItem(name: "lng", value: String(location.longitude)),
                ]
            } ?? []
        let response: [AreaResponse] = try await api.request("GET", "v1/areas", query: query)
        return response.map(\.area)
    }

    private func remember(_ restaurant: Restaurant) -> Restaurant {
        Self.remember(restaurant)
        return restaurant
    }

    /// Keeps a card the server sent, so its page shows it while the full place loads.
    static func remember(_ restaurant: Restaurant) {
        if loaded[restaurant.id] == nil { loaded[restaurant.id] = restaurant }
    }

    private func suspendUntilCancelled() async throws -> Never {
        while true {
            try await Task.sleep(for: .seconds(60))
        }
    }
}
