//
//  TestServices.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

/// The sample services a view model test runs on, with defaults of its own and a queue whose writes it can read.
@MainActor
struct TestServices {
    let defaults: UserDefaults
    let restaurants: SampleRestaurantService
    let interactions = ScriptedInteractionsService()
    let queue: InteractionQueue
    let location: LocationService

    init(scenario: SampleScenario = .normal) throws {
        defaults = try #require(UserDefaults(suiteName: "MatchaTests-\(UUID().uuidString)"))
        restaurants = SampleRestaurantService(scenario: scenario, delay: .zero)
        queue = InteractionQueue(service: interactions) { _ in .zero }
        // NOTE: Use my location is on by default, so the tests turn it off and never ask for the device's location.
        defaults.set(false, forKey: Constants.useLocationOnKey)
        location = LocationService(defaults: defaults)
    }

    func savedStore(_ savedIDs: [Restaurant.ID] = []) -> SavedStore {
        SavedStore(restaurants: restaurants, interactions: queue, savedIDs: savedIDs)
    }

    func discover() -> DiscoverViewModel {
        DiscoverViewModel(restaurants: restaurants, interactions: queue, location: location)
    }

    /// What reached the server once every queued write is sent.
    func sent() async -> [Interaction] {
        await queue.waitUntilIdle()
        return interactions.sent
    }
}
