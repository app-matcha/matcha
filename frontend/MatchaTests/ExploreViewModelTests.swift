//
//  ExploreViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct ExploreViewModelTests {
    private func makeViewModel() throws -> ExploreViewModel {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        return ExploreViewModel(service: ListsService(), defaults: defaults)
    }

    @Test func listsEachPlaceOnce() throws {
        let viewModel = try makeViewModel()
        let ids = viewModel.places.map(\.restaurantID)

        #expect(Set(ids).count == ids.count)
        #expect(ids.contains("ryoshi"))
    }

    @Test func featuredListIsTheRankedOne() throws {
        let viewModel = try makeViewModel()

        #expect(viewModel.featuredList?.kind == .ranked)
        #expect(viewModel.otherLists.contains { $0.id == viewModel.featuredList?.id } == false)
    }

    @Test func mapShowsEveryPlaceOrTheShelfBeingShown() throws {
        let viewModel = try makeViewModel()
        #expect(viewModel.pins().allSatisfy { $0.coordinate != nil })
        #expect(viewModel.pins().count > viewModel.hot.count)

        viewModel.showShelf(title: "Hot right now", places: viewModel.hot)
        #expect(viewModel.pins().allSatisfy { SampleData.hotRestaurantIDs.contains($0.restaurantID) })

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
    }

    @Test func typingSuggestsACuisineAndMatches() throws {
        let viewModel = try makeViewModel()
        viewModel.query = "sus"

        #expect(viewModel.suggestedCuisine == "Sushi")
        #expect(viewModel.matchingLists.map(\.id) == ["sushi-worth-booking"])

        viewModel.query = "ryo"
        #expect(viewModel.matchingPlaces.map(\.restaurantID) == ["ryoshi"])
    }

    @Test func searchShowsOnTheMapAndIsRemembered() throws {
        let viewModel = try makeViewModel()
        viewModel.query = "Japanese"
        viewModel.submit()

        let pins = viewModel.pins().map(\.restaurantID)
        #expect(pins.contains("ryoshi"))
        #expect(pins.contains("corrupio") == false)
        #expect(viewModel.recentSearches == ["Japanese"])

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.query.isEmpty)
    }

    @Test func recentSearchesKeepTheNewestFiveWithoutRepeats() throws {
        let viewModel = try makeViewModel()
        for text in ["a", "b", "c", "d", "e", "f", "B"] {
            viewModel.remember(text)
        }

        #expect(viewModel.recentSearches == ["B", "f", "e", "d", "c"])
    }
}
