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
        return ExploreViewModel(service: ListsService(usesBackend: false), defaults: defaults)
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

    @Test func filterPicksThePins() throws {
        let viewModel = try makeViewModel()

        viewModel.filter = .saved
        #expect(viewModel.pins(savedIDs: ["corrupio"]).map(\.restaurantID) == ["corrupio"])

        viewModel.filter = .hot
        #expect(viewModel.pins(savedIDs: []).allSatisfy { SampleData.hotRestaurantIDs.contains($0.restaurantID) })

        viewModel.filter = .all
        #expect(viewModel.pins(savedIDs: []).allSatisfy { $0.coordinate != nil })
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

        let pins = viewModel.pins(savedIDs: []).map(\.restaurantID)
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
