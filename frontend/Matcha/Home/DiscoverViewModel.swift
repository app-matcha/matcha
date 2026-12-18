//
//  DiscoverViewModel.swift
//  Matcha
//

import Foundation
import OSLog

@MainActor @Observable
final class DiscoverViewModel {
    private let service: any RestaurantService
    private let interactions: InteractionQueue
    private let location: LocationService
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "discover")

    /// The deck follows the user's location until they pick an area.
    private var prefersNearby = true

    /// Changes with every load, so a refill that started before it is thrown away.
    private var loadID = UUID()
    private(set) var refill: Task<Void, Never>?
    private var loadedAt: Date?
    private var isFetching = false
    private var lastSwipe: (restaurant: Restaurant, action: SwipeAction)?
    private var lastSwipeID = UUID()
    private var matchRule = MatchRule()

    private(set) var state: State = .loading

    private var dealt = DealtCards()
    private(set) var isOffline = false
    private(set) var selectedArea: Area?

    /// True when the deck was built around the user's location rather than `selectedArea`.
    private(set) var isNearby = false
    private(set) var areas: [Area] = []
    var areaPicker = AreaPickerPresentation()
    var match: Restaurant?
    var isWhyPresented = false
    private(set) var undoRestaurant: Restaurant?
    private(set) var isFewerToastPresented = false

    init(restaurants: any RestaurantService, interactions: InteractionQueue, location: LocationService) {
        service = restaurants
        self.interactions = interactions
        self.location = location
    }

    /// The first card is the top of the deck.
    var cards: [Restaurant] {
        dealt.cards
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
                areas = try await service.areas(near: nil)
                // NOTE: the first of the areas with the most places.
                selectedArea = areas.max { $0.placeCount < $1.placeCount }
            }
            guard let selectedArea else {
                state = .empty
                return
            }
            let near = prefersNearby ? await location.current() : nil
            let deck = try await service.deck(areaID: selectedArea.id, near: near)
            guard loadID == self.loadID else { return }
            isNearby = near != nil
            dealt.removeAll()
            dealt.deal(deck)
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
        let isStale = loadedAt.map { now.timeIntervalSince($0) > Self.staleAfter } ?? false
        switch state {
        case .loading where !isFetching && refill == nil, .empty,
            .loaded where isStale:
            await load()
        case .loading, .loaded, .failed:
            break
        }
    }

    /// A like can show the match; see `MatchRule`.
    /// Does nothing unless `restaurantID` is still the top card, so a swipe already acted on can't take the next one.
    func swipe(_ action: SwipeAction, restaurantID: Restaurant.ID, savedStore: SavedStore) {
        guard dealt.top?.id == restaurantID else { return }
        let restaurant = dealt.removeTop()
        let origin = dealt.origin(of: restaurant.id)
        let swipe = SwipeRecord(
            id: UUID(),
            restaurantId: restaurant.id,
            deckId: origin?.deckID,
            position: origin?.position,
            action: action,
            clientTs: .now
        )
        interactions.enqueue(.swipe(swipe))
        lastSwipe = (restaurant, action)
        lastSwipeID = swipe.id
        undoRestaurant = nil
        switch action {
        case .like:
            if matchRule.like(restaurant) { match = restaurant }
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
        case .like: matchRule.unlike()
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

    func useMyLocation() async {
        areaPicker.isPresented = false
        guard let near = await location.current(asking: true) else {
            areaPicker.showLocationDenied()
            return
        }
        do {
            let nearby = try await service.areas(near: near)
            areas = nearby
            let measured = nearby.compactMap { area in area.distance.map { (area, $0) } }
            selectedArea = measured.min { $0.1 < $1.1 }?.0 ?? selectedArea
        } catch {
            // NOTE: the deck still follows the location; only the area name stays the last one.
            logger.warning("Couldn’t load the areas near the user: \(error.localizedDescription)")
        }
        prefersNearby = true
        await load()
    }

    func selectArea(_ area: Area) async {
        areaPicker.isPresented = false
        selectedArea = area
        prefersNearby = false
        await load()
    }

    /// Closes the match too, since the user just turned it down.
    func showFewer(like restaurant: Restaurant) {
        interactions.enqueue(.reject(restaurant.id))
        isWhyPresented = false
        match = nil
        isFewerToastPresented = true
    }

    func dismissFewerToast() {
        isFewerToastPresented = false
    }

    private func refillIfLow() {
        let isLow = dealt.hasMore && cards.count <= Self.refillBelow
        guard isLow || cards.isEmpty, refill == nil, let selectedArea else { return }
        let loadID = self.loadID
        refill = Task {
            let near = isNearby ? await location.current() : nil
            let deck: Deck?
            do {
                deck = try await service.deck(areaID: selectedArea.id, near: near)
            } catch {
                logger.warning("Couldn’t refill the deck: \(error.localizedDescription)")
                deck = nil
            }
            guard loadID == self.loadID else { return }
            refill = nil
            if let deck {
                dealt.deal(deck)
            }
            if cards.isEmpty {
                state = deck == nil ? .failed : .empty
            } else {
                state = .loaded
            }
        }
    }

    private func undo(_ swipeID: UUID) {
        interactions.enqueue(.undoSwipe(swipeID))
    }

    private func restore(_ restaurant: Restaurant) {
        dealt.restore(restaurant)
        lastSwipe = nil
        undoRestaurant = nil
        state = .loaded
    }

    /// FR-017 of the Discover spec: the next batch is fetched when this many cards or fewer are left.
    private static let refillBelow = 5
    private static let staleAfter: TimeInterval = 10 * 60
}
