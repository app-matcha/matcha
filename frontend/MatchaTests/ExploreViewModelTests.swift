//
//  ExploreViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct ExploreViewModelTests {
    private func makeViewModel() async throws -> ExploreViewModel {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = ExploreViewModel(service: ListsService(usesBackend: false), defaults: defaults)
        await viewModel.load()
        return viewModel
    }

    @Test func listsEachPlaceOnce() async throws {
        let viewModel = try await makeViewModel()
        let ids = viewModel.places.map(\.restaurantID)

        #expect(Set(ids).count == ids.count)
        #expect(ids.contains("ryoshi"))
    }

    @Test func featuredListIsTheRankedOne() async throws {
        let viewModel = try await makeViewModel()

        #expect(viewModel.featuredList?.kind == .ranked)
        #expect(viewModel.otherLists.contains { $0.id == viewModel.featuredList?.id } == false)
    }

    @Test func mapShowsEveryPlace() async throws {
        let viewModel = try await makeViewModel()
        #expect(viewModel.phase == .loaded)
        #expect(viewModel.pins.count == viewModel.places.count { $0.coordinate != nil })
    }

    @Test func aShelfPageListsThatShelfsPlaces() async throws {
        let viewModel = try await makeViewModel()

        #expect(viewModel.places(on: .hot).map(\.restaurantID) == SampleData.hotRestaurantIDs)
        #expect(viewModel.places(on: .new).map(\.restaurantID) == SampleData.newRestaurantIDs)
    }

    @Test func typingSuggestsACuisineAndMatches() async throws {
        let viewModel = try await makeViewModel()
        viewModel.query = "sus"
        await viewModel.findMatches()

        #expect(viewModel.suggestedCuisine == "Sushi")
        #expect(viewModel.matchingLists.map(\.id) == ["sushi-worth-booking"])

        viewModel.query = "ryo"
        await viewModel.findMatches()
        #expect(viewModel.matchingPlaces.map(\.restaurantID) == ["ryoshi"])
    }

    @Test func searchShowsOnTheMapAndIsRemembered() async throws {
        let viewModel = try await makeViewModel()
        #expect(await viewModel.search(for: "Japanese"))

        let pins = viewModel.pins.map(\.restaurantID)
        #expect(pins.contains("ryoshi"))
        #expect(pins.contains("corrupio") == false)
        #expect(viewModel.recentSearches == ["Japanese"])

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.query.isEmpty)
    }

    @Test func clearingTheFieldTakesTheSearchOffTheMap() async throws {
        let viewModel = try await makeViewModel()
        #expect(await viewModel.search(for: "Japanese"))

        viewModel.query = ""
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.pins.count == viewModel.places.count { $0.coordinate != nil })
    }

    @Test func aSuggestedCuisineRunsAsASearchAndFillsTheField() async throws {
        let viewModel = try await makeViewModel()
        viewModel.query = "sus"
        #expect(viewModel.hasUnrunQuery)
        #expect(await viewModel.search(for: "Sushi"))

        #expect(viewModel.query == "Sushi")
        #expect(viewModel.searchResult?.query == "Sushi")
        #expect(viewModel.hasUnrunQuery == false)
        #expect(viewModel.recentSearches == ["Sushi"])
    }

    @Test func typingAfterASearchOffersSuggestionsAgain() async throws {
        let viewModel = try await makeViewModel()
        #expect(await viewModel.search(for: "Japanese"))

        viewModel.query = "sus"
        #expect(viewModel.hasUnrunQuery)
        #expect(viewModel.searchResult?.query == "Japanese")
    }

    @Test func tooShortASearchDoesNotRun() async throws {
        let viewModel = try await makeViewModel()

        #expect(await viewModel.search(for: " a ") == false)
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.recentSearches.isEmpty)
    }

    @Test func recentSearchesKeepTheNewestFiveWithoutRepeats() async throws {
        let viewModel = try await makeViewModel()
        for text in ["a", "b", "c", "d", "e", "f", "B"] {
            viewModel.remember(text)
        }

        #expect(viewModel.recentSearches == ["B", "f", "e", "d", "c"])
    }
}
