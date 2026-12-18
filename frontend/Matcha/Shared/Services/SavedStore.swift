//
//  SavedStore.swift
//  Matcha
//

import Observation

/// The single owner of saved state; the app injects one instance into the environment.
@MainActor @Observable final class SavedStore {
    /// Newest first.
    private(set) var savedIDs: [Restaurant.ID]
    /// True when the last refresh failed, so `savedIDs` may be missing places saved on the server.
    private(set) var hasRefreshFailed = false

    private let interactions: InteractionsService
    private let restaurants: RestaurantService

    init(
        savedIDs: [Restaurant.ID] = Constants.usesBackend || SampleScenario.current == .savedEmpty
            ? []
            : SampleData.savedRestaurantIDs,
        interactions: InteractionsService = .init(),
        restaurants: RestaurantService = .init()
    ) {
        self.savedIDs = savedIDs
        self.interactions = interactions
        self.restaurants = restaurants
    }

    func refresh() async {
        do {
            if let ids = try await restaurants.savedIDs() { savedIDs = ids }
            hasRefreshFailed = false
        } catch {
            if !Task.isCancelled { hasRefreshFailed = true }
        }
    }

    func isSaved(_ id: Restaurant.ID) -> Bool {
        savedIDs.contains(id)
    }

    func save(_ id: Restaurant.ID) {
        guard !isSaved(id) else { return }
        savedIDs.insert(id, at: 0)
        Task { try? await interactions.save(id) }
    }

    func unsave(_ id: Restaurant.ID) {
        guard isSaved(id) else { return }
        savedIDs.removeAll { $0 == id }
        Task { try? await interactions.unsave(id) }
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
