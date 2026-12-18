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
    /// Where each card dealt since the last load came from. A card the server deals again is dropped.
    private var dealt: [Restaurant.ID: (deck: UUID?, position: Int)] = [:]
    private var hasMore = false
    /// Changes with every load, so a refill that started before it is thrown away.
    private var loadID = UUID()
    private(set) var refill: Task<Void, Never>?
    private var loadedAt: Date?
    private var isFetching = false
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
    var isAreaPickerPresented = false
    /// True from when the area picker opens until its dismissal finishes, which can be after `isAreaPickerPresented`
    /// turns false.
    private var isAreaPickerOnScreen = false
    private var isLocationDeniedPending = false
    var match: Restaurant?
    var isWhyPresented = false
    private(set) var undoRestaurant: Restaurant?
    private(set) var isFewerToastPresented = false

    init(
        restaurants: RestaurantService = .init(),
        interactions: InteractionsService = .init(),
        location: LocationService = .shared
    ) {
        service = restaurants
        self.interactions = interactions
        self.location = location
    }

    /// Only the last swipe can be rewound.
    var canRewind: Bool {
        lastSwipe != nil
    }

    func load() async {
        state = .loading
        let loadID = UUID()
        self.loadID = loadID
        refill?.cancel()
        refill = nil
        isFetching = true
        defer { if loadID == self.loadID { isFetching = false } }
        do {
            if selectedArea == nil {
                areas = try await service.areas()
                selectedArea =
                    areas.first { $0.id == SampleData.defaultAreaID }
                    ?? areas.max { $0.placeCount < $1.placeCount }
            }
            guard let selectedArea else {
                state = .empty
                return
            }
            let near = prefersNearby ? await location.current() : nil
            let deck = try await service.deck(areaID: selectedArea.id, near: near)
            guard loadID == self.loadID else { return }
            isNearby = near != nil
            dealt = [:]
            cards = []
            deal(deck)
            isOffline = deck.isOffline
            loadedAt = .now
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

    /// Home calls this when it appears and when the app comes back, so places published since show up.
    func refreshIfNeeded(now: Date = .now) async {
        switch state {
        case .loading:
            if !isFetching, refill == nil {
                await load()
            }
        case .empty:
            await load()
        case .loaded:
            if let loadedAt, now.timeIntervalSince(loadedAt) > Self.staleAfter {
                await load()
            }
        case .failed:
            break
        }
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
            deckId: dealt[restaurant.id]?.deck,
            position: dealt[restaurant.id]?.position,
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
            state = .loading
        }
        refillIfLow()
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

    func pickAnotherArea() {
        isAreaPickerPresented = true
        isAreaPickerOnScreen = true
    }

    /// Home calls this once the area picker has finished closing.
    func areaPickerDidDismiss() {
        isAreaPickerOnScreen = false
        if isLocationDeniedPending {
            isLocationDeniedPending = false
            isLocationDenied = true
        }
    }

    func useMyLocation() async {
        isAreaPickerPresented = false
        guard let near = await location.current(asking: true) else {
            showLocationDenied()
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
        isAreaPickerPresented = false
        selectedArea = area
        prefersNearby = false
        await load()
    }

    /// Closes the match too, since the user just turned it down.
    func showFewer(like restaurant: Restaurant) {
        Task { try? await interactions.reject(restaurant.id) }
        isWhyPresented = false
        match = nil
        isFewerToastPresented = true
    }

    func dismissFewerToast() {
        isFewerToastPresented = false
    }

    /// Waits for the area picker to finish closing first: an alert presented during its dismissal is dropped.
    func showLocationDenied() {
        if isAreaPickerOnScreen {
            isLocationDeniedPending = true
        } else {
            isLocationDenied = true
        }
    }

    /// Adds the cards of `deck` that were not dealt before to the bottom of the deck.
    private func deal(_ deck: Deck) {
        var added = false
        for (position, restaurant) in deck.restaurants.enumerated() where dealt[restaurant.id] == nil {
            dealt[restaurant.id] = (deck.id, position)
            cards.append(restaurant)
            added = true
        }
        // NOTE: a batch with nothing new means the server keeps dealing swipes it has not recorded; asking again
        // would loop.
        hasMore = deck.hasMore && added
    }

    private func refillIfLow() {
        let isLow = hasMore && cards.count <= Self.refillBelow
        guard isLow || cards.isEmpty, refill == nil, let selectedArea else { return }
        let loadID = self.loadID
        refill = Task {
            let near = isNearby ? await location.current() : nil
            let deck = try? await service.deck(areaID: selectedArea.id, near: near)
            guard loadID == self.loadID else { return }
            refill = nil
            if let deck {
                deal(deck)
            }
            if cards.isEmpty {
                state = deck == nil ? .failed : .empty
            } else {
                state = .loaded
            }
        }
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

    /// FR-017 of the Discover spec: the next batch is fetched when this many cards or fewer are left.
    private static let refillBelow = 5
    private static let staleAfter: TimeInterval = 10 * 60
}
