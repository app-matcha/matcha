//
//  RestaurantService.swift
//  Matcha
//

import Foundation

final class RestaurantService {
    private let scenario: SampleScenario
    private let delay: Duration
    private var hasFailedDeck = false

    init(scenario: SampleScenario = .current, delay: Duration = .milliseconds(600)) {
        self.scenario = scenario
        self.delay = delay
    }

    func deck(areaID: Area.ID) async throws -> Deck {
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
        default:
            return Deck(restaurants: SampleData.restaurants, isOffline: false)
        }
    }

    func restaurant(id: Restaurant.ID) -> Restaurant? {
        SampleData.restaurants.first { $0.id == id }
    }

    /// Returns the known restaurants in the order of `ids`.
    func restaurants(ids: [Restaurant.ID]) async throws -> [Restaurant] {
        try await Task.sleep(for: delay)
        if scenario == .savedLoading {
            try await suspendUntilCancelled()
        }
        return ids.compactMap(restaurant(id:))
    }

    func areas() -> [Area] {
        SampleData.areas
    }

    func placeCount(areaID: Area.ID) -> Int {
        42
    }

    private func suspendUntilCancelled() async throws -> Never {
        while true {
            try await Task.sleep(for: .seconds(60))
        }
    }
}
