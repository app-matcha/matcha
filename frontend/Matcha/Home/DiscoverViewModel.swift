//
//  DiscoverViewModel.swift
//  Matcha
//

import Foundation

@MainActor @Observable
final class DiscoverViewModel {
    enum State {
        case loading
        case loaded
        case empty
        case failed
    }

    private let service: RestaurantService
    private let profiles: ProfileService
    private var lastSwipe: (restaurant: Restaurant, action: SwipeAction)?
    private var likeCount = 0
    private var hasShownMatch = false

    private(set) var state: State = .loading
    /// The first card is the top of the deck.
    private(set) var cards: [Restaurant] = []
    private(set) var isOffline = false
    private(set) var selectedArea: Area
    let areas: [Area]
    var filters = DiscoverFilters()
    private(set) var placeCount: Int
    var isFiltersPresented = false
    var isAreaPickerPresented = false
    var match: Restaurant?
    var isWhyPresented = false
    private(set) var undoRestaurant: Restaurant?
    let balance: LeavesBalance

    init(
        restaurants: RestaurantService = .init(),
        rewards: RewardsService = .init(),
        profiles: ProfileService = .init()
    ) {
        service = restaurants
        self.profiles = profiles
        areas = restaurants.areas()
        let area = areas.first { $0.id == SampleData.defaultAreaID } ?? areas[0]
        selectedArea = area
        placeCount = restaurants.placeCount(areaID: area.id)
        balance = rewards.balance()
    }

    /// Only the last swipe can be rewound.
    var canRewind: Bool {
        lastSwipe != nil
    }

    func load() async {
        state = .loading
        do {
            let deck = try await service.deck(areaID: selectedArea.id)
            cards = deck.restaurants
            isOffline = deck.isOffline
            lastSwipe = nil
            undoRestaurant = nil
            state = cards.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            return
        } catch {
            state = .failed
        }
    }

    func retry() async {
        await load()
    }

    /// A like shows the match when the place fits at least 90 %, an earlier like
    /// happened this session, and no match has been shown yet this session.
    /// Does nothing unless `restaurantID` is still the top card, so a swipe already acted on can't take the next one.
    func swipe(_ action: SwipeAction, restaurantID: Restaurant.ID, savedStore: SavedStore) {
        guard cards.first?.id == restaurantID else { return }
        let restaurant = cards.removeFirst()
        lastSwipe = (restaurant, action)
        undoRestaurant = nil
        switch action {
        case .like:
            if restaurant.tasteFit >= 90, likeCount > 0, !hasShownMatch {
                match = restaurant
                hasShownMatch = true
            }
            likeCount += 1
        case .skip:
            break
        case .save:
            savedStore.save(restaurant.id)
            undoRestaurant = restaurant
        }
        if cards.isEmpty {
            state = .empty
        }
    }

    func rewind(savedStore: SavedStore) {
        guard let lastSwipe else { return }
        switch lastSwipe.action {
        case .like: likeCount -= 1
        case .skip: break
        case .save: savedStore.unsave(lastSwipe.restaurant.id)
        }
        restore(lastSwipe.restaurant)
    }

    func undoSave(savedStore: SavedStore) {
        guard let undoRestaurant else { return }
        savedStore.unsave(undoRestaurant.id)
        restore(undoRestaurant)
    }

    func dismissUndo() {
        undoRestaurant = nil
    }

    func widenRange() {
        filters.distanceKm = 2
        isFiltersPresented = true
    }

    func pickAnotherArea() {
        isAreaPickerPresented = true
    }

    func resetFilters() {
        filters = DiscoverFilters()
    }

    func applyFilters() async {
        isFiltersPresented = false
        await load()
    }

    func selectArea(_ area: Area) async {
        selectedArea = area
        placeCount = service.placeCount(areaID: area.id)
        Task { await profiles.sync(homeAreaID: area.id) }
        await load()
    }

    func dismissWhy() {
        isWhyPresented = false
    }

    private func restore(_ restaurant: Restaurant) {
        cards.insert(restaurant, at: 0)
        lastSwipe = nil
        undoRestaurant = nil
        state = .loaded
    }
}
