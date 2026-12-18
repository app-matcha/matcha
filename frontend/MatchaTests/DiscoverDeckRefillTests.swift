//
//  DiscoverDeckRefillTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

/// How Home's deck refills, reloads and changes area.
@MainActor
struct DiscoverDeckRefillTests {
    @Test func lastSwipeEmptiesTheDeck() async throws {
        let services = try TestServices()
        let viewModel = services.discover()
        await viewModel.load()

        skipAll(viewModel, store: services.savedStore())
        #expect(viewModel.state == .loading)
        await viewModel.refill?.value

        #expect(viewModel.state == .empty)
    }

    @Test func emptyDeckAsksAgainWhenHomeReappears() async throws {
        let services = try TestServices()
        let viewModel = services.discover()
        await viewModel.load()
        skipAll(viewModel, store: services.savedStore())
        await viewModel.refill?.value

        await viewModel.refreshIfNeeded()

        #expect(viewModel.state == .loaded)
    }

    @Test func deckReloadsOnlyOnceStale() async throws {
        let services = try TestServices()
        let viewModel = services.discover()
        await viewModel.load()
        viewModel.swipe(.skip, restaurantID: "forno-da-graca", savedStore: services.savedStore())

        await viewModel.refreshIfNeeded(now: .now.addingTimeInterval(5 * 60))
        #expect(viewModel.cards.count == SampleData.restaurants.count - 1)

        await viewModel.refreshIfNeeded(now: .now.addingTimeInterval(11 * 60))
        #expect(viewModel.cards.count == SampleData.restaurants.count)
    }

    @Test func refillsWhenFewCardsAreLeft() async throws {
        let services = try TestServices(scenario: .homeRefill)
        let viewModel = services.discover()
        await viewModel.load()
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.prefix(3).map(\.id))

        viewModel.swipe(.skip, restaurantID: viewModel.cards[0].id, savedStore: services.savedStore())
        await viewModel.refill?.value

        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst().map(\.id))
        #expect(viewModel.state == .loaded)
    }

    @Test func swipingFasterThanTheRefillWaitsForIt() async throws {
        let services = try TestServices(scenario: .homeRefill)
        let viewModel = services.discover()
        await viewModel.load()

        skipAll(viewModel, store: services.savedStore())
        #expect(viewModel.state == .loading)
        await viewModel.refill?.value

        #expect(viewModel.state == .loaded)
        #expect(viewModel.cards.map(\.id) == SampleData.restaurants.dropFirst(3).map(\.id))
    }

    @Test func selectingAnAreaReloadsItsDeck() async throws {
        let services = try TestServices()
        let viewModel = services.discover()
        await viewModel.load()
        viewModel.swipe(.skip, restaurantID: "forno-da-graca", savedStore: services.savedStore())
        let chiado = try #require(viewModel.areas.first { $0.id == "chiado" })
        viewModel.areaPicker.open()

        await viewModel.selectArea(chiado)

        #expect(!viewModel.areaPicker.isPresented)
        #expect(viewModel.selectedArea == chiado)
        #expect(viewModel.cards.count == SampleData.restaurants.count)
        #expect(!viewModel.canRewind)
    }

    @Test func locationDeniedAlertWaitsForTheAreaPickerToClose() {
        var picker = AreaPickerPresentation()
        picker.open()
        picker.isPresented = false

        picker.showLocationDenied()
        #expect(!picker.isLocationDenied)

        picker.didDismiss()
        #expect(picker.isLocationDenied)
    }

    @Test func locationDeniedAlertShowsAtOnceWithNoPickerOpen() {
        var picker = AreaPickerPresentation()

        picker.showLocationDenied()

        #expect(picker.isLocationDenied)
    }

    private func skipAll(_ viewModel: DiscoverViewModel, store: SavedStore) {
        while let top = viewModel.cards.first {
            viewModel.swipe(.skip, restaurantID: top.id, savedStore: store)
        }
    }
}
