//
//  SavedStore.swift
//  Matcha
//

import Observation

/// The single owner of saved state; the app injects one instance into the environment.
@MainActor @Observable final class SavedStore {
    /// Newest first.
    private(set) var savedIDs: [Restaurant.ID]

    init(
        savedIDs: [Restaurant.ID] = Constants.usesBackend || SampleScenario.current == .savedEmpty
            ? []
            : SampleData.savedRestaurantIDs
    ) {
        self.savedIDs = savedIDs
    }

    func isSaved(_ id: Restaurant.ID) -> Bool {
        savedIDs.contains(id)
    }

    func save(_ id: Restaurant.ID) {
        guard !isSaved(id) else { return }
        savedIDs.insert(id, at: 0)
    }

    func unsave(_ id: Restaurant.ID) {
        savedIDs.removeAll { $0 == id }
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
