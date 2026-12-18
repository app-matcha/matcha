//
//  ExploreViewModel.swift
//  Matcha
//

import CoreLocation
import Foundation
import OSLog

@MainActor @Observable final class ExploreViewModel {
    private(set) var phase = Phase.loading
    private(set) var lists: [PlaceList] = []
    private(set) var visits: [Restaurant.ID: Date] = [:]

    /// Every place on the shelves, the user's saves and the lists, once.
    private(set) var places: [ListPlace] = []
    private(set) var hot: [ListPlace] = []
    private(set) var new: [ListPlace] = []
    private(set) var matchingPlaces: [ListPlace] = []
    private(set) var recentSearches: [String]
    private(set) var searchResult: ExploreSearchResult?

    /// True when the search for what is typed failed, as opposed to finding nothing.
    private(set) var isSearchFailed = false
    var query = ""

    private let service: any ListsService
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "explore")
    private var near: CLLocationCoordinate2D?

    init(service: any ListsService, defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
        recentSearches = defaults.stringArray(forKey: Self.recentSearchesKey) ?? []
    }

    var featuredList: PlaceList? {
        lists.first { $0.kind == .ranked }
    }

    var otherLists: [PlaceList] {
        lists.filter { $0.id != featuredList?.id }
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The cuisine word the query starts, such as "Seafood" for "sea", offered as "every place of that kind".
    var suggestedCuisine: String? {
        guard !trimmedQuery.isEmpty else { return nil }
        let words = (places + matchingPlaces).flatMap { $0.cuisine.components(separatedBy: " · ") }
        var seen = Set<String>()
        let cuisines = words.filter { !$0.isEmpty && seen.insert($0).inserted }
        return cuisines.first { cuisine in
            cuisine.localizedStandardRange(of: trimmedQuery)?.lowerBound == cuisine.startIndex
        }
    }

    var matchingLists: [PlaceList] {
        guard !trimmedQuery.isEmpty else { return [] }
        return lists.filter { $0.title.localizedStandardContains(trimmedQuery) }
    }

    static let recentSearchesKey = "exploreRecentSearches"
    private static let recentLimit = 5

    /// Loads the shelves, the lists and the saved places. If any fails, a screen already loaded keeps what it shows,
    /// and one that isn't shows the error with Try Again.
    func load(near: CLLocationCoordinate2D? = nil) async {
        self.near = near
        if phase == .failed { phase = .loading }
        do {
            let shelves = try await service.shelves(near: near)
            let lists = try await service.lists()
            let saved = try await service.saved()
            hot = shelves.hot
            new = shelves.new
            self.lists = lists
            visits = service.visits(now: .now, calendar: .current)
            var seen = Set<Restaurant.ID>()
            let candidates = hot + new + saved + lists.flatMap(\.places)
            places = candidates.filter { seen.insert($0.restaurantID).inserted }
            phase = .loaded
        } catch {
            guard !Task.isCancelled else { return }
            logger.error("Couldn’t load Explore: \(error.localizedDescription)")
            if phase != .loaded { phase = .failed }
        }
    }

    func list(id: PlaceList.ID) -> PlaceList? {
        lists.first { $0.id == id }
    }

    func progress(of list: PlaceList) -> ListProgress {
        ListProgress(list: list, visits: visits)
    }

    /// The pins on the map: the search result or shelf being shown, otherwise every place.
    func pins() -> [ListPlace] {
        (searchResult?.places ?? places).filter { $0.coordinate != nil }
    }

    /// Shows a shelf's places on the map, like a search, after its See all.
    func showShelf(title: String, places: [ListPlace]) {
        searchResult = ExploreSearchResult(title: title, outcome: .success(places))
    }

    /// Finds the places for what is typed so far.
    func search() async {
        let text = trimmedQuery
        guard !text.isEmpty else {
            matchingPlaces = []
            isSearchFailed = false
            return
        }
        let found = await matches(for: text)
        guard text == trimmedQuery else { return }
        switch found {
        case .success(let places):
            matchingPlaces = places
            isSearchFailed = false
        case .failure:
            matchingPlaces = []
            isSearchFailed = true
        }
    }

    /// Shows every place of `cuisine` on the map.
    func showCuisine(_ cuisine: String) async {
        remember(cuisine)
        searchResult = ExploreSearchResult(title: cuisine, outcome: await matches(for: cuisine))
    }

    /// Runs the typed query: every place whose name or cuisine matches.
    func submit() async {
        let text = trimmedQuery
        guard !text.isEmpty else { return }
        remember(text)
        searchResult = ExploreSearchResult(title: text, outcome: await matches(for: text))
    }

    private func matches(for text: String) async -> Result<[ListPlace], any Error> {
        do {
            return .success(try await service.search(text, near: near))
        } catch {
            logger.error("Couldn’t search Explore: \(error.localizedDescription)")
            return .failure(error)
        }
    }

    /// A recent search runs again as it was typed.
    func runRecent(_ text: String) async {
        query = text
        await submit()
    }

    func remember(_ text: String) {
        recentSearches.removeAll { $0.localizedCaseInsensitiveCompare(text) == .orderedSame }
        recentSearches.insert(text, at: 0)
        recentSearches = Array(recentSearches.prefix(Self.recentLimit))
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func clearSearch() {
        searchResult = nil
        query = ""
        matchingPlaces = []
        isSearchFailed = false
    }

    enum Phase {
        case loading, failed, loaded
    }
}
