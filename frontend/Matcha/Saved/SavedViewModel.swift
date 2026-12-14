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
    }

    private let service: RestaurantService

    private(set) var state: State = .loading
    private(set) var restaurants: [Restaurant] = []
    var selectedCuisine: String?
    var searchText = ""

    init(restaurants: RestaurantService = .init()) {
        service = restaurants
    }

    /// The cuisines across the saved places, most common first, for the filter chips.
    var cuisines: [String] {
        let counts = Dictionary(restaurants.flatMap { Set($0.cuisineTags) }.map { ($0, 1) }, uniquingKeysWith: +)
        return counts
            .sorted { lhs, rhs in
                lhs.value == rhs.value
                    ? lhs.key.localizedStandardCompare(rhs.key) == .orderedAscending
                    : lhs.value > rhs.value
            }
            .map(\.key)
    }

    var visibleRestaurants: [Restaurant] {
        guard let selectedCuisine else { return restaurants }
        return restaurants.filter { $0.cuisineTags.contains(selectedCuisine) }
    }

    var searchResults: [Restaurant] {
        guard !searchText.isEmpty else { return restaurants }
        return restaurants.filter {
            $0.name.localizedStandardContains(searchText)
                || String(localized: $0.cuisine).localizedStandardContains(searchText)
        }
    }

    var isEmpty: Bool {
        state == .loaded && restaurants.isEmpty
    }

    func load(savedIDs: [Restaurant.ID]) async {
        guard let loaded = try? await service.restaurants(ids: savedIDs) else { return }
        restaurants = loaded
        state = .loaded
        if let selectedCuisine, !cuisines.contains(selectedCuisine) {
            self.selectedCuisine = nil
        }
    }
}
