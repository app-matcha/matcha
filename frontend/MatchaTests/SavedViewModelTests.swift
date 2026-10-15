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

    @Test func startsLoadingThenLoads() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state == .loading)

        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)

        #expect(viewModel.state == .loaded)
        #expect(viewModel.restaurants.map(\.id) == SampleData.savedRestaurantIDs)
    }

    @Test func savedLoadingScenarioStaysLoading() async {
        let viewModel = makeViewModel(scenario: .savedLoading)
        let task = Task { await viewModel.load(savedIDs: SampleData.savedRestaurantIDs) }
        task.cancel()
        await task.value

        #expect(viewModel.state == .loading)
        #expect(viewModel.isEmpty == false)
    }

    @Test func emptyWhenNothingSaved() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: [])

        #expect(viewModel.isEmpty)
    }

    @Test func categoryFiltersToRamen() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.selectedCategory = .ramen

        #expect(viewModel.visibleRestaurants.map(\.id) == ["ramen-alfama", "ramen-koi"])
    }

    @Test func searchIsCaseAndDiacriticInsensitive() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.searchText = "RAMEN"

        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])

        viewModel.searchText = "graca"
        #expect(viewModel.searchResults.map(\.id) == ["forno-da-graca"])
    }

    @Test func searchMatchesCuisine() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.searchText = "japanese"

        #expect(viewModel.searchResults.map(\.id) == ["ramen-alfama", "ramen-koi"])
    }

    @Test func clearingSearchShowsAll() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.searchText = "ramen"
        viewModel.searchText = ""

        #expect(viewModel.searchResults.count == SampleData.savedRestaurantIDs.count)
    }
}
