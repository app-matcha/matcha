//
//  DiscoverViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct DiscoverViewModelTests {
    private let services: TestServices
    private let store: SavedStore
    private let viewModel: DiscoverViewModel

    init() throws {
        services = try TestServices()
        store = services.savedStore()
        viewModel = services.discover()
    }

    @Test func loadsTheDeckOfTheAreaWithTheMostPlaces() async {
        #expect(viewModel.state == .loading)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.map(\.id))
        #expect(viewModel.selectedArea?.id == SampleData.defaultAreaID)
        #expect(!viewModel.isNearby)
        #expect(!viewModel.canRewind)
    }

    @Test func deckWithNothingLeftIsEmpty() async throws {
        let viewModel = try TestServices(scenario: .homeEmpty).discover()

        await viewModel.load()

        #expect(viewModel.state == .empty)
    }

    @Test func deckThatFailsToLoadSaysSo() async throws {
        let viewModel = try TestServices(scenario: .homeError).discover()

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test func retryAfterAFailureLoads() async throws {
        let viewModel = try TestServices(scenario: .homeError).discover()
        await viewModel.load()

        await viewModel.retry()

        #expect(viewModel.state == .loaded)
    }

    @Test func offlineDeckIsFlagged() async throws {
        let viewModel = try TestServices(scenario: .homeOffline).discover()

        await viewModel.load()

        #expect(viewModel.isOffline)
        #expect(viewModel.cards.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func swipeIsSentWithWhereTheCardWasDealt() async throws {
        await viewModel.load()

        viewModel.swipe(.skip, restaurantID: "forno-da-graca", savedStore: store)

        #expect(viewModel.cards.first?.id == "ramen-alfama")
        #expect(viewModel.canRewind)
        let sent = await services.sent()
        guard case .swipe(let swipe) = try #require(sent.first) else {
            Issue.record("Expected a swipe, sent \(sent)")
            return
        }
        #expect(swipe.restaurantId == "forno-da-graca")
        #expect(swipe.action == .skip)
        #expect(swipe.position == 0)
    }

    @Test func swipeOnACardAlreadyGoneDoesNothing() async {
        await viewModel.load()
        viewModel.swipe(.save, restaurantID: "forno-da-graca", savedStore: store)

        viewModel.swipe(.skip, restaurantID: "forno-da-graca", savedStore: store)

        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst().map(\.id))
        #expect(viewModel.undoRestaurant?.id == "forno-da-graca")
        #expect(await services.sent().count == 2)
    }

    @Test func saveIsSavedAndOffersUndo() async {
        await viewModel.load()

        viewModel.swipe(.save, restaurantID: "forno-da-graca", savedStore: store)

        #expect(store.savedIDs == ["forno-da-graca"])
        #expect(viewModel.undoRestaurant?.id == "forno-da-graca")
        #expect(await services.sent().contains(.save("forno-da-graca")))
    }

    @Test func undoSaveTakesBackTheSwipeAndTheSave() async {
        await viewModel.load()
        viewModel.swipe(.save, restaurantID: "forno-da-graca", savedStore: store)

        viewModel.undoSave(savedStore: store)

        #expect(store.savedIDs.isEmpty)
        #expect(viewModel.undoRestaurant == nil)
        #expect(viewModel.cards.first?.id == "forno-da-graca")
        let sent = await services.sent()
        #expect(sent.count == 4)
        #expect(sent.last == .unsave("forno-da-graca"))
    }

    @Test func rewindRestoresTheLastCardOnce() async {
        await viewModel.load()
        viewModel.swipe(.skip, restaurantID: "forno-da-graca", savedStore: store)
        viewModel.swipe(.save, restaurantID: "ramen-alfama", savedStore: store)

        viewModel.rewind(savedStore: store)

        #expect(viewModel.cards.first?.id == "ramen-alfama")
        #expect(store.savedIDs.isEmpty)
        #expect(!viewModel.canRewind)
    }

    @Test func secondLikeOfAGoodFitShowsTheMatchOnce() async {
        await viewModel.load()
        viewModel.swipe(.like, restaurantID: "forno-da-graca", savedStore: store)
        #expect(viewModel.match == nil)

        viewModel.swipe(.like, restaurantID: "ramen-alfama", savedStore: store)
        #expect(viewModel.match?.id == "ramen-alfama")

        viewModel.match = nil
        viewModel.swipe(.like, restaurantID: viewModel.cards[0].id, savedStore: store)
        #expect(viewModel.match == nil)
    }

    @Test func showFewerRejectsThePlaceAndConfirms() async throws {
        await viewModel.load()
        viewModel.swipe(.like, restaurantID: "forno-da-graca", savedStore: store)
        viewModel.swipe(.like, restaurantID: "ramen-alfama", savedStore: store)
        let match = try #require(viewModel.match)
        viewModel.isWhyPresented = true

        viewModel.showFewer(like: match)

        #expect(viewModel.match == nil)
        #expect(!viewModel.isWhyPresented)
        #expect(viewModel.isFewerToastPresented)
        #expect(await services.sent().last == .reject("ramen-alfama"))
    }
}
