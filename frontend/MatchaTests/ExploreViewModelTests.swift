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

    @Test func mapShowsEveryPlaceOrTheShelfBeingShown() async {
        await viewModel.load()
        let pinned = viewModel.pins().map(\.coordinate)
        let everyPinPlaced = pinned.allSatisfy { $0 != nil }
        #expect(everyPinPlaced)
        #expect(viewModel.pins().count > viewModel.hot.count)

        viewModel.showShelf(title: "Hot right now", places: viewModel.hot)
        let shown = viewModel.pins().map(\.restaurantID)
        let onlyHot = shown.allSatisfy { SampleData.hotRestaurantIDs.contains($0) }
        #expect(onlyHot)

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
    }

    @Test func typingSuggestsACuisineAndMatches() async {
        await viewModel.load()
        viewModel.query = "sus"
        await viewModel.search()

        #expect(viewModel.suggestedCuisine == "Sushi")
        #expect(viewModel.matchingLists.map(\.id) == ["sushi-worth-booking"])

        viewModel.query = "ryo"
        await viewModel.search()
        #expect(viewModel.matchingPlaces.map(\.restaurantID) == ["ryoshi"])
    }

    @Test func failedSearchSaysSoInsteadOfFindingNothing() async {
        await viewModel.load()
        service.error = URLError(.notConnectedToInternet)
        viewModel.query = "ramen"

        await viewModel.search()

        #expect(viewModel.isSearchFailed)
        #expect(viewModel.matchingPlaces.isEmpty)
    }

    @Test func searchShowsOnTheMapAndIsRemembered() async {
        await viewModel.load()
        viewModel.query = "Japanese"
        await viewModel.submit()

        let pins = viewModel.pins().map(\.restaurantID)
        #expect(pins.contains("ryoshi"))
        #expect(!pins.contains("corrupio"))
        #expect(viewModel.recentSearches == ["Japanese"])

        viewModel.clearSearch()
        #expect(viewModel.searchResult == nil)
        #expect(viewModel.query.isEmpty)
    }

    @Test func submittedSearchThatFailsIsMarkedFailed() async {
        await viewModel.load()
        service.error = URLError(.timedOut)
        viewModel.query = "Japanese"

        await viewModel.submit()

        #expect(viewModel.searchResult?.isFailed == true)
    }

    @Test func recentSearchesKeepTheNewestFiveWithoutRepeats() {
        for text in ["a", "b", "c", "d", "e", "f", "B"] {
            viewModel.remember(text)
        }

        #expect(viewModel.recentSearches == ["B", "f", "e", "d", "c"])
    }
}
