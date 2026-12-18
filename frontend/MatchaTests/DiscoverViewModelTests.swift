//
//  DiscoverViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct DiscoverViewModelTests {
    private func makeViewModel(scenario: SampleScenario = .normal) -> DiscoverViewModel {
        DiscoverViewModel(restaurants: RestaurantService(scenario: scenario, delay: .zero))
    }

    private func loadedViewModel() async -> DiscoverViewModel {
        let viewModel = makeViewModel()
        await viewModel.load()
        return viewModel
    }

    @Test func loadsDeckInSampleOrder() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state == .loading)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.map(\.id))
        #expect(viewModel.selectedArea?.id == SampleData.defaultAreaID)
        // NOTE: tests never grant location, so the deck falls back to the default area.
        #expect(!viewModel.isNearby)
        #expect(!viewModel.canRewind)
    }

    @Test func homeErrorFailsThenRetryLoads() async {
        let viewModel = makeViewModel(scenario: .homeError)
        await viewModel.load()
        #expect(viewModel.state == .failed)

        await viewModel.retry()

        #expect(viewModel.state == .loaded)
        #expect(!viewModel.cards.isEmpty)
    }

    @Test func homeEmptyShowsNoMoreEats() async {
        let viewModel = makeViewModel(scenario: .homeEmpty)
        await viewModel.load()

        #expect(viewModel.state == .empty)
    }

    @Test func offlineFlagsDeck() async {
        let viewModel = makeViewModel(scenario: .homeOffline)
        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.isOffline)
        #expect(viewModel.cards.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func skipAdvances() async {
        let viewModel = await loadedViewModel()
        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: SavedStore(savedIDs: []))

        #expect(viewModel.cards.first?.id == "ramen-alfama")
        #expect(viewModel.canRewind)
        #expect(viewModel.undoRestaurant == nil)
    }

    @Test func swipeOnACardAlreadyGoneRemovesNothing() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        let top = viewModel.cards[0].id
        viewModel.swipe(.save, restaurantID: top, savedStore: store)
        viewModel.swipe(.skip, restaurantID: top, savedStore: store)

        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst().map(\.id))
        #expect(store.savedIDs == [top])
        #expect(viewModel.undoRestaurant?.id == top)
    }

    @Test func saveAddsToSavedStoreAndOffersUndo() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.save, restaurantID: viewModel.cards[0].id, savedStore: store)

        #expect(store.savedIDs == ["forno-da-graca"])
        #expect(viewModel.undoRestaurant?.id == "forno-da-graca")
        #expect(viewModel.cards.first?.id == "ramen-alfama")
    }

    @Test func undoSaveRemovesItAndRestoresCard() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.save, restaurantID: viewModel.cards[0].id, savedStore: store)
        viewModel.undoSave(savedStore: store)

        #expect(store.savedIDs.isEmpty)
        #expect(viewModel.undoRestaurant == nil)
        #expect(viewModel.cards.first?.id == "forno-da-graca")
    }

    @Test func rewindRestoresLastCardThenDisables() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: store)
        viewModel.swipe(.save, restaurantID: viewModel.cards[0].id, savedStore: store)

        viewModel.rewind(savedStore: store)

        #expect(viewModel.cards.first?.id == "ramen-alfama")
        #expect(store.savedIDs.isEmpty)
        #expect(viewModel.undoRestaurant == nil)
        #expect(!viewModel.canRewind)
    }

    @Test func matchOnSecondLikeAtFit90() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        #expect(viewModel.match == nil)

        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)

        #expect(viewModel.match?.id == "ramen-alfama")
    }

    @Test func matchShownOncePerSession() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        viewModel.match = nil

        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)

        #expect(viewModel.match == nil)
    }

    @Test func showFewerClosesTheMatchAndConfirms() async throws {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        let match = try #require(viewModel.match)
        viewModel.isWhyPresented = true

        viewModel.showFewer(like: match)

        #expect(viewModel.match == nil)
        #expect(!viewModel.isWhyPresented)
        #expect(viewModel.isFewerToastPresented)
        #expect(!viewModel.cards.contains { $0.id == match.id })

        viewModel.dismissFewerToast()

        #expect(!viewModel.isFewerToastPresented)
    }

    @Test func lastSwipeEmptiesDeck() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        for _ in SampleData.restaurants {
            viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: store)
        }
        #expect(viewModel.state == .loading)

        await viewModel.refill?.value

        #expect(viewModel.cards.isEmpty)
        #expect(viewModel.state == .empty)
    }

    @Test func emptyDeckAsksAgainWhenHomeReappears() async {
        let viewModel = await loadedViewModel()
        let store = SavedStore(savedIDs: [])
        while let top = viewModel.cards.first {
            viewModel.swipe(.skip, restaurantID: top.id, savedStore: store)
        }
        await viewModel.refill?.value
        #expect(viewModel.state == .empty)

        await viewModel.refreshIfNeeded()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.map(\.id))
    }

    @Test func deckReloadsOnlyOnceStale() async {
        let viewModel = await loadedViewModel()
        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: SavedStore(savedIDs: []))

        await viewModel.refreshIfNeeded(now: .now.addingTimeInterval(5 * 60))
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst().map(\.id))

        await viewModel.refreshIfNeeded(now: .now.addingTimeInterval(11 * 60))
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.map(\.id))
    }

    @Test func refillsWhenFewCardsAreLeft() async {
        let viewModel = makeViewModel(scenario: .homeRefill)
        await viewModel.load()
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.prefix(3).map(\.id))
        #expect(viewModel.refill == nil)

        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: SavedStore(savedIDs: []))
        await viewModel.refill?.value

        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst().map(\.id))
        #expect(viewModel.state == .loaded)
    }

    @Test func swipingFasterThanTheRefillWaitsForItInsteadOfShowingEmpty() async {
        let viewModel = makeViewModel(scenario: .homeRefill)
        let store = SavedStore(savedIDs: [])
        await viewModel.load()
        for _ in 0..<3 {
            viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: store)
        }
        #expect(viewModel.state == .loading)

        await viewModel.refill?.value

        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst(3).map(\.id))
    }

    @Test func emptyOnlyAfterTheLastBatchIsSwiped() async {
        let viewModel = makeViewModel(scenario: .homeRefill)
        let store = SavedStore(savedIDs: [])
        await viewModel.load()
        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: store)
        await viewModel.refill?.value
        while let top = viewModel.cards.first {
            viewModel.swipe(.skip, restaurantID: top.id, savedStore: store)
        }
        await viewModel.refill?.value

        #expect(viewModel.refill == nil)
        #expect(viewModel.state == .empty)
    }

    @Test func selectAreaReloads() async throws {
        let viewModel = await loadedViewModel()
        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: SavedStore(savedIDs: []))
        let chiado = try #require(viewModel.areas.first { $0.id == "chiado" })

        viewModel.pickAnotherArea()
        await viewModel.selectArea(chiado)

        #expect(!viewModel.isAreaPickerPresented)
        #expect(viewModel.selectedArea == chiado)
        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.map(\.id))
        #expect(!viewModel.canRewind)
    }

    @Test func locationDeniedAlertWaitsForTheAreaPickerToClose() async {
        let viewModel = await loadedViewModel()
        viewModel.pickAnotherArea()
        viewModel.isAreaPickerPresented = false

        viewModel.showLocationDenied()
        #expect(!viewModel.isLocationDenied)

        viewModel.areaPickerDidDismiss()
        #expect(viewModel.isLocationDenied)
    }

    @Test func locationDeniedAlertShowsAtOnceWithNoPickerOpen() async {
        let viewModel = await loadedViewModel()

        viewModel.showLocationDenied()

        #expect(viewModel.isLocationDenied)
    }
}
