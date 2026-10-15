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
    var selectedCategory: FoodCategory?
    var searchText = ""

    init(restaurants: RestaurantService = .init()) {
        service = restaurants
    }

    var visibleRestaurants: [Restaurant] {
        guard let selectedCategory else { return restaurants }
        return restaurants.filter { $0.category == selectedCategory }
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
    }
}
