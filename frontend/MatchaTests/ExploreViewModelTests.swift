//
//  ExploreViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct ExploreViewModelTests {
    private let service = FailingListsService()
    private let viewModel: ExploreViewModel

    init() throws {
        let defaults = try #require(UserDefaults(suiteName: "ExploreViewModelTests-\(UUID().uuidString)"))
        viewModel = ExploreViewModel(service: service, defaults: defaults)
    }

    @Test func listsEachPlaceOnce() async {
        await viewModel.load()
        let ids = viewModel.places.map(\.restaurantID)

        #expect(Set(ids).count == ids.count)
        #expect(ids.contains("ryoshi"))
    }

    @Test func featuredListIsTheRankedOne() async {
        await viewModel.load()

        #expect(viewModel.featuredList?.kind == .ranked)
        #expect(!viewModel.otherLists.contains { $0.id == viewModel.featuredList?.id })
    }

    @Test func failedFirstLoadShowsTheError() async {
        service.error = URLError(.notConnectedToInternet)

        await viewModel.load()

        #expect(viewModel.phase == .failed)
        #expect(viewModel.lists.isEmpty)
    }

    @Test func failedReloadKeepsWhatIsShown() async {
        await viewModel.load()
        service.error = URLError(.timedOut)

        await viewModel.load()

        #expect(viewModel.phase == .loaded)
        #expect(!viewModel.lists.isEmpty)
    }

    @Test func mapShowsEveryPlace() async {
        await viewModel.load()

        #expect(viewModel.pins.count == viewModel.places.count { $0.coordinate != nil })
        #expect(viewModel.pins.count > viewModel.hot.count)
    }

    @Test func aShelfPageListsThatShelfsPlaces() async {
        await viewModel.load()

        #expect(viewModel.places(on: .hot).map(\.restaurantID) == SampleData.hotRestaurantIDs)
        #expect(viewModel.places(on: .new).map(\.restaurantID) == SampleData.newRestaurantIDs)
    }

    @Test func typingSuggestsACuisineAndMatches() async {
        await viewModel.load()
        viewModel.query = "sus"
        await viewModel.findMatches()

        #expect(viewModel.suggestedCuisine == "Sushi")
        #expect(viewModel.matchingLists.map(\.id) == ["sushi-worth-booking"])

        viewModel.query = "ryo"
        await viewModel.findMatches()
        #expect(viewModel.matchingPlaces.map(\.restaurantID) == ["ryoshi"])
    }

    @Test func failedLookupSaysSoInsteadOfFindingNothing() async {
        await viewModel.load()
        service.error = URLError(.notConnectedToInternet)
        viewModel.query = "ramen"

        await viewModel.findMatches()

        #expect(viewModel.isSearchFailed)
        #expect(!viewModel.findsNothing)
        #expect(viewModel.matchingPlaces.isEmpty)
    }

    @Test func searchShowsOnTheMapAndIsRemembered() async {
        await viewModel.load()
        #expect(await viewModel.search(for: "Japanese"))

        let pins = viewModel.pins.map(\.restaurantID)
        #expect(pins.contains("ryoshi"))
        #expect(!pins.contains("corrupio"))
        #expect(viewModel.recentSearches == ["Japanese"])

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.query.isEmpty)
    }

    @Test func failedSearchIsMarkedFailedAndNotRemembered() async {
        await viewModel.load()
        service.error = URLError(.timedOut)

        #expect(await viewModel.search(for: "Japanese"))

        #expect(viewModel.searchResult?.isFailed == true)
        #expect(viewModel.recentSearches.isEmpty)
    }

    @Test func clearingTheFieldTakesTheSearchOffTheMap() async {
        await viewModel.load()
        #expect(await viewModel.search(for: "Japanese"))

        viewModel.query = ""
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.pins.count == viewModel.places.count { $0.coordinate != nil })
    }

    @Test func aSuggestedCuisineRunsAsASearchAndFillsTheField() async {
        await viewModel.load()
        viewModel.query = "sus"
        #expect(viewModel.hasUnrunQuery)
        #expect(await viewModel.search(for: "Sushi"))

        #expect(viewModel.query == "Sushi")
        #expect(viewModel.searchResult?.title == "Sushi")
        #expect(!viewModel.hasUnrunQuery)
        #expect(viewModel.recentSearches == ["Sushi"])
    }

    @Test func typingAfterASearchOffersSuggestionsAgain() async {
        await viewModel.load()
        #expect(await viewModel.search(for: "Japanese"))

        viewModel.query = "sus"
        #expect(viewModel.hasUnrunQuery)
        #expect(viewModel.searchResult?.title == "Japanese")
    }

    @Test func tooShortASearchDoesNotRun() async {
        await viewModel.load()

        #expect(await viewModel.search(for: " a ") == false)
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.recentSearches.isEmpty)
    }

    @Test func recentSearchesKeepTheNewestFiveWithoutRepeats() {
        for text in ["a", "b", "c", "d", "e", "f", "B"] {
            viewModel.remember(text)
        }

        #expect(viewModel.recentSearches == ["B", "f", "e", "d", "c"])
    }
}
