//
//  SavedViewModel.swift
//  Matcha
//

import Foundation

@MainActor @Observable
final class SavedViewModel {
    enum State {
        case loading
        case loaded
        case failed
    }

    private let service: RestaurantService

    private(set) var state: State = .loading
    private(set) var restaurants: [Restaurant] = []
    var searchText = ""

    init(restaurants: RestaurantService = .init()) {
        service = restaurants
    }

    var searchResults: [Restaurant] {
        guard !searchText.isEmpty else { return restaurants }
        return restaurants.filter { restaurant in
            restaurant.name.localizedStandardContains(searchText)
                || String(localized: restaurant.cuisine).localizedStandardContains(searchText)
        }
    }

    var isEmpty: Bool {
        state == .loaded && restaurants.isEmpty
    }

    var showsSearch: Bool {
        state != .failed && !isEmpty
    }

    func load(from savedStore: SavedStore) async {
        // NOTE: the launch refresh can fail before the guest session exists, so try it once more here.
        if savedStore.hasRefreshFailed {
            await savedStore.refresh()
        }
        guard !savedStore.hasRefreshFailed else {
            if !Task.isCancelled { state = .failed }
            return
        }
        do {
            restaurants = try await service.restaurants(ids: savedStore.savedIDs)
            state = .loaded
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }

    func remove(_ id: Restaurant.ID, from savedStore: SavedStore) {
        savedStore.unsave(id)
        restaurants.removeAll { $0.id == id }
        if restaurants.isEmpty { searchText = "" }
    }

    func retry(savedStore: SavedStore) async {
        state = .loading
        await load(from: savedStore)
    }
}
