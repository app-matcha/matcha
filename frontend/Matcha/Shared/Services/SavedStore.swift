//
//  SavedStore.swift
//  Matcha
//

import OSLog
import Observation

/// The single owner of saved state; the app injects one instance into the environment.
@MainActor @Observable final class SavedStore {
    /// Newest first.
    private(set) var savedIDs: [Restaurant.ID]
    /// True when the last refresh failed, so `savedIDs` may be missing places saved on the server.
    private(set) var hasRefreshFailed = false

    private let restaurants: any RestaurantService
    private let interactions: InteractionQueue
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "saved")

    init(restaurants: any RestaurantService, interactions: InteractionQueue, savedIDs: [Restaurant.ID] = []) {
        self.restaurants = restaurants
        self.interactions = interactions
        self.savedIDs = savedIDs
    }

    func refresh() async {
        do {
            savedIDs = try await restaurants.savedIDs()
            hasRefreshFailed = false
        } catch {
            guard !Task.isCancelled else { return }
            logger.error("Couldn’t load the saved places: \(error.localizedDescription)")
            hasRefreshFailed = true
        }
    }

    func isSaved(_ id: Restaurant.ID) -> Bool {
        savedIDs.contains(id)
    }

    func save(_ id: Restaurant.ID) {
        guard !isSaved(id) else { return }
        savedIDs.insert(id, at: 0)
        interactions.enqueue(.save(id))
    }

    func unsave(_ id: Restaurant.ID) {
        guard isSaved(id) else { return }
        savedIDs.removeAll { $0 == id }
        interactions.enqueue(.unsave(id))
    }

    func removeAll() {
        savedIDs.removeAll()
    }

    func toggle(_ id: Restaurant.ID) {
        if isSaved(id) {
            unsave(id)
        } else {
            save(id)
        }
    }
}
