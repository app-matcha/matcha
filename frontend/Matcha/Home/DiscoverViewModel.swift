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
    private let interactions: InteractionsService
    private let location: LocationService
    /// The deck follows the user's location until they pick an area.
    private var prefersNearby = true
    var isLocationDenied = false
    private var deckID: UUID?
    private var positions: [Restaurant.ID: Int] = [:]
    private var lastSwipe: (restaurant: Restaurant, action: SwipeAction)?
    private var lastSwipeID = UUID()
    private var likeCount = 0
    private var hasShownMatch = false

    private(set) var state: State = .loading
    /// The first card is the top of the deck.
    private(set) var cards: [Restaurant] = []
    private(set) var isOffline = false
    private(set) var selectedArea: Area?
    /// True when the deck was built around the user's location rather than `selectedArea`.
    private(set) var isNearby = false
    private(set) var areas: [Area] = []
    var filters = DiscoverFilters()
    var isFiltersPresented = false
    var isAreaPickerPresented = false
    var match: Restaurant?
    var isWhyPresented = false
    private(set) var undoRestaurant: Restaurant?
    let balance: LeavesBalance

    init(
        restaurants: RestaurantService = .init(),
        rewards: RewardsService = .init(),
        interactions: InteractionsService = .init(),
        location: LocationService = .shared
    ) {
        service = restaurants
        self.interactions = interactions
        self.location = location
        balance = rewards.balance()
    }

    var placeCount: Int {
        selectedArea?.placeCount ?? 0
    }

    /// Only the last swipe can be rewound.
    var canRewind: Bool {
        lastSwipe != nil
    }

    func load() async {
        state = .loading
        do {
            if selectedArea == nil {
                areas = try await service.areas()
                selectedArea = areas.first { $0.id == SampleData.defaultAreaID }
                    ?? areas.max { $0.placeCount < $1.placeCount }
            }
            guard let selectedArea else {
                state = .empty
                return
            }
            let near = prefersNearby ? await location.current() : nil
            isNearby = near != nil
            let deck = try await service.deck(areaID: selectedArea.id, near: near, filters: filters)
            cards = deck.restaurants
            deckID = deck.id
            positions = Dictionary(uniqueKeysWithValues: deck.restaurants.enumerated().map { ($1.id, $0) })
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
        let swipe = SwipeRecord(
            id: UUID(),
            restaurantId: restaurant.id,
            deckId: deckID,
            position: positions[restaurant.id],
            action: action.rawValue,
            clientTs: .now
        )
        Task { try? await interactions.record(swipe) }
        lastSwipe = (restaurant, action)
        lastSwipeID = swipe.id
        undoRestaurant = nil
        switch action {
        case .like:
            if let tasteFit = restaurant.tasteFit, tasteFit >= 90, likeCount > 0, !hasShownMatch {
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
        undo(lastSwipeID)
        switch lastSwipe.action {
        case .like: likeCount -= 1
        case .skip: break
        case .save: savedStore.unsave(lastSwipe.restaurant.id)
        }
        restore(lastSwipe.restaurant)
    }

    func undoSave(savedStore: SavedStore) {
        guard let undoRestaurant else { return }
        undo(lastSwipeID)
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

    func useMyLocation() async {
        isAreaPickerPresented = false
        guard let near = await location.current(asking: true) else {
            isLocationDenied = true
            return
        }
        if let nearby = try? await service.areas(near: near) {
            areas = nearby
            let measured = nearby.compactMap { area in area.distance.map { (area, $0) } }
            selectedArea = measured.min { $0.1 < $1.1 }?.0 ?? selectedArea
        }
        prefersNearby = true
        await load()
    }

    func selectArea(_ area: Area) async {
        selectedArea = area
        prefersNearby = false
        await load()
    }

    func dismissWhy() {
        isWhyPresented = false
    }

    private func undo(_ swipeID: UUID) {
        Task { try? await interactions.undo(swipeID: swipeID) }
    }

    private func restore(_ restaurant: Restaurant) {
        cards.insert(restaurant, at: 0)
        lastSwipe = nil
        undoRestaurant = nil
        state = .loaded
    }
}
