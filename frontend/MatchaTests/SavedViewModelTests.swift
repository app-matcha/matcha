//
//  SavedViewModelTests.swift
//  MatchaTests
//

import Testing

@testable import Matcha

@MainActor
struct SavedViewModelTests {
    private func makeViewModel(scenario: SampleScenario = .normal) -> SavedViewModel {
        SavedViewModel(restaurants: RestaurantService(scenario: scenario, delay: .zero))
    }

    private func makeStore(
        _ savedIDs: [Restaurant.ID] = SampleData.savedRestaurantIDs,
        scenario: SampleScenario = .normal
    ) -> SavedStore {
        SavedStore(savedIDs: savedIDs, restaurants: RestaurantService(scenario: scenario, delay: .zero))
    }

    @Test func startsLoadingThenLoads() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state == .loading)

        await viewModel.load(from: makeStore())

        #expect(viewModel.state == .loaded)
        #expect(viewModel.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func savedLoadingScenarioStaysLoading() async {
        let viewModel = makeViewModel(scenario: .savedLoading)
        let task = Task { await viewModel.load(from: makeStore()) }
        task.cancel()
        await task.value

        #expect(viewModel.state == .loading)
        #expect(viewModel.isEmpty == false)
    }

    @Test func emptyWhenNothingSaved() async {
        let viewModel = makeViewModel()
        await viewModel.load(from: makeStore([]))

        #expect(viewModel.isEmpty)
    }

    @Test func failedLoadIsNotEmptyAndRetryLoads() async {
        let viewModel = makeViewModel(scenario: .savedError)
        let store = makeStore()
        await viewModel.load(from: store)

        #expect(viewModel.state == .failed)
        #expect(!viewModel.isEmpty)
        #expect(!viewModel.showsSearch)

        await viewModel.retry(savedStore: store)

        #expect(viewModel.state == .loaded)
        #expect(viewModel.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func loadRetriesAFailedRefresh() async {
        let store = makeStore([], scenario: .savedError)
        await store.refresh()
        #expect(store.hasRefreshFailed)

        let viewModel = makeViewModel()
        await viewModel.load(from: store)

        #expect(!store.hasRefreshFailed)
        #expect(viewModel.isEmpty)
    }

    @Test func removeUnsavesAndDropsThePlaceAtOnce() async {
        let viewModel = makeViewModel()
        let store = makeStore()
        await viewModel.load(from: store)
        let id = SampleData.savedRestaurantIDs[0]

        viewModel.remove(id, from: store)

        #expect(!store.isSaved(id))
        #expect(!viewModel.restaurants.map(\.id).contains(id))
    }

    @Test func removingTheLastPlaceClearsSearchAndShowsEmpty() async {
        let id = SampleData.savedRestaurantIDs[0]
        let viewModel = makeViewModel()
        let store = makeStore([id])
        await viewModel.load(from: store)
        viewModel.searchText = "a"

        viewModel.remove(id, from: store)

        #expect(viewModel.isEmpty)
        #expect(viewModel.searchText.isEmpty)
        #expect(!viewModel.showsSearch)
    }

    @Test func searchIsCaseAndDiacriticInsensitive() async {
        let viewModel = makeViewModel()
        await viewModel.load(from: makeStore())
        viewModel.searchText = "RAMEN"

        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])

        viewModel.searchText = "graca"
        #expect(viewModel.searchResults.map(\.id) == ["forno-da-graca"])
    }

    @Test func searchMatchesCuisine() async {
        let viewModel = makeViewModel()
        await viewModel.load(from: makeStore())
        viewModel.searchText = "japanese"

        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])
    }

    @Test func clearingSearchShowsAll() async {
        let viewModel = makeViewModel()
        await viewModel.load(from: makeStore())
        viewModel.searchText = "ramen"
        viewModel.searchText = ""

        #expect(viewModel.searchResults.count == SampleData.savedRestaurantIDs.count)
    }
}
