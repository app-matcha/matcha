//
//  SavedViewModelTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct SavedViewModelTests {
    private func makeViewModel() -> SavedViewModel {
        SavedViewModel(restaurants: RestaurantService(scenario: .normal, delay: .zero))
    }

    @Test func emptyWhenNothingSaved() async {
        let viewModel = makeViewModel()
        #expect(!viewModel.isEmpty)

        await viewModel.load(savedIDs: [])

        #expect(viewModel.isEmpty)
    }

    @Test func cuisinesComeFromSavedPlacesMostCommonFirst() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)

        #expect(viewModel.cuisines == ["Japanese", "Portuguese", "Ramen", "Seafood", "Italian", "Pizza"])
    }

    @Test func cuisineMatchesAnyTagOnThePlace() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.selectedCuisine = "Portuguese"

        #expect(viewModel.visibleRestaurants.map(\.id) == ["sardinha-feliz", "taberna-1910"])
    }

    @Test func unsavingTheLastPlaceOfACuisineClearsTheFilter() async {
        let viewModel = makeViewModel()
        await viewModel.load(savedIDs: SampleData.savedRestaurantIDs)
        viewModel.selectedCuisine = "Pizza"

        await viewModel.load(savedIDs: ["ramen-alfama", "taberna-1910"])

        #expect(viewModel.selectedCuisine == nil)
        #expect(viewModel.visibleRestaurants.map(\.id) == ["ramen-alfama", "taberna-1910"])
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
        viewModel.searchText = ""

        #expect(viewModel.searchResults.count == SampleData.savedRestaurantIDs.count)
    }
}
