//
//  SavedViewModelTests.swift
//  MatchaTests
//

import Testing

@testable import Matcha

@MainActor
struct SavedViewModelTests {
    @Test func startsLoadingThenLoads() async throws {
        let services = try TestServices()
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        #expect(viewModel.state == .loading)

        await viewModel.load(from: services.savedStore(SampleData.savedRestaurantIDs))

        #expect(viewModel.state == .loaded)
        #expect(viewModel.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func cancelledLoadStaysLoading() async throws {
        let services = try TestServices(scenario: .savedLoading)
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        let store = services.savedStore(SampleData.savedRestaurantIDs)
        let task = Task { await viewModel.load(from: store) }
        task.cancel()
        await task.value

        #expect(viewModel.state == .loading)
        #expect(!viewModel.isEmpty)
    }

    @Test func emptyWhenNothingSaved() async throws {
        let services = try TestServices()
        let viewModel = SavedViewModel(restaurants: services.restaurants)

        await viewModel.load(from: services.savedStore())

        #expect(viewModel.isEmpty)
    }

    // NOTE: the savedError scenario fails the first call for the saved IDs and the first for the places.
    @Test func failedLoadIsNotEmptyAndRetryLoads() async throws {
        let services = try TestServices(scenario: .savedError)
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        let store = services.savedStore(SampleData.savedRestaurantIDs)
        await viewModel.load(from: store)

        #expect(viewModel.state == .failed)
        #expect(!viewModel.isEmpty)
        #expect(!viewModel.showsSearch)

        await viewModel.retry(savedStore: store)
        #expect(store.hasRefreshFailed)
        #expect(viewModel.state == .failed)

        await viewModel.retry(savedStore: store)
        #expect(!store.hasRefreshFailed)
        #expect(viewModel.state == .loaded)
        #expect(viewModel.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func removeUnsavesAndDropsThePlaceAtOnce() async throws {
        let services = try TestServices()
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        let store = services.savedStore(SampleData.savedRestaurantIDs)
        await viewModel.load(from: store)
        let id = SampleData.savedRestaurantIDs[0]

        viewModel.remove(id, from: store)

        #expect(!store.isSaved(id))
        #expect(!viewModel.restaurants.map(\.id).contains(id))
        #expect(await services.sent() == [.unsave(id)])
    }

    @Test func removingTheLastPlaceClearsSearchAndShowsEmpty() async throws {
        let services = try TestServices()
        let id = SampleData.savedRestaurantIDs[0]
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        let store = services.savedStore([id])
        await viewModel.load(from: store)
        viewModel.searchText = "a"

        viewModel.remove(id, from: store)

        #expect(viewModel.isEmpty)
        #expect(viewModel.searchText.isEmpty)
        #expect(!viewModel.showsSearch)
    }

    @Test func searchIgnoresCaseAndAccentsAndMatchesCuisine() async throws {
        let services = try TestServices()
        let viewModel = SavedViewModel(restaurants: services.restaurants)
        await viewModel.load(from: services.savedStore(SampleData.savedRestaurantIDs))

        viewModel.searchText = "RAMEN"
        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])

        viewModel.searchText = "graca"
        #expect(viewModel.searchResults.map(\.id) == ["forno-da-graca"])

        viewModel.searchText = "japanese"
        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])

        viewModel.searchText = ""
        #expect(viewModel.searchResults.count == SampleData.savedRestaurantIDs.count)
    }
}
