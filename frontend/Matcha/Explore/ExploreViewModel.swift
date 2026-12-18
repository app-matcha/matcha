//
//  ExploreViewModel.swift
//  Matcha
//

import CoreLocation
import Foundation

@MainActor @Observable final class ExploreViewModel {
    enum Phase {
        case loading, failed, loaded
    }

    private static let recentSearchesKey = "exploreRecentSearches"
    private static let recentLimit = 5

    private(set) var phase = Phase.loading
    private(set) var lists: [PlaceList] = []
    private(set) var visits: [Restaurant.ID: Date] = [:]
    /// Every place on the shelves, the user's saves and the lists, once.
    private(set) var places: [ListPlace] = []
    private(set) var hot: [ListPlace] = []
    private(set) var new: [ListPlace] = []
    private(set) var recentSearches: [String]
    /// The search that ran, which the map and the lowered sheet show.
    private(set) var searchResult: ExploreSearchResult?
    /// True when the last lookup for what is typed couldn't reach the server.
    private(set) var searchFailed = false
    var query = "" {
        didSet {
            guard query != oldValue else { return }
            searchRun += 1
            searchFailed = false
            if query.isEmpty {
                searchResult = nil
                matches = nil
            }
        }
    }

    private let service: ListsService
    private let defaults: UserDefaults
    private var near: CLLocationCoordinate2D?
    /// The places found for the query as it was typed, offered under the field.
    private var matches: ExploreSearchResult?
    /// Counts searches and changes to the query, so a search that comes back after the user has moved on is dropped.
    private var searchRun = 0

    init(service: ListsService = .init(), defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
        recentSearches = defaults.stringArray(forKey: Self.recentSearchesKey) ?? []
    }

    func load(near: CLLocationCoordinate2D? = nil) async {
        self.near = near
        if phase == .failed { phase = .loading }
        async let lists = try? service.lists()
        async let saved = try? service.saved()
        do {
            let shelves = try await service.shelves(near: near)
            hot = shelves.hot
            new = shelves.new
        } catch {
            // A load cut short by a page being pushed runs again when the user comes back.
            if phase != .loaded && !Task.isCancelled { phase = .failed }
            return
        }
        self.lists = await lists ?? []
        visits = service.visits()
        var seen = Set<Restaurant.ID>()
        let candidates = hot + new + (await saved ?? []) + self.lists.flatMap(\.places)
        places = candidates.filter { seen.insert($0.restaurantID).inserted }
        phase = .loaded
    }

    var featuredList: PlaceList? {
        lists.first { $0.kind == .ranked }
    }

    var otherLists: [PlaceList] {
        lists.filter { $0.id != featuredList?.id }
    }

    func list(id: PlaceList.ID) -> PlaceList? {
        lists.first { $0.id == id }
    }

    func progress(of list: PlaceList) -> ListProgress {
        ListProgress(list: list, visits: visits)
    }

    /// The pins on the map: the search result being shown, otherwise every place.
    var pins: [ListPlace] {
        (searchResult?.places ?? places).filter { $0.coordinate != nil }
    }

    func places(on shelf: ShelfRoute) -> [ListPlace] {
        switch shelf {
        case .hot: hot
        case .new: new
        }
    }

    // MARK: - Search

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var hasQuery: Bool {
        !trimmedQuery.isEmpty
    }

    /// True while something is typed that no search has run for, which is when the suggestions show.
    var hasUnrunQuery: Bool {
        hasQuery && searchResult == nil
    }

    var matchingPlaces: [ListPlace] {
        matches?.places ?? []
    }

    var matchingLists: [PlaceList] {
        guard hasQuery else { return [] }
        return lists.filter { $0.title.localizedStandardContains(trimmedQuery) }
    }

    /// The cuisine word the query starts, such as "Seafood" for "sea", offered as "every place of that kind".
    var suggestedCuisine: String? {
        guard hasQuery else { return nil }
        let words = (places + matchingPlaces).flatMap { $0.cuisine.components(separatedBy: " · ") }
        var seen = Set<String>()
        let cuisines = words.filter { !$0.isEmpty && seen.insert($0).inserted }
        return cuisines.first { cuisine in
            cuisine.localizedStandardRange(of: trimmedQuery)?.lowerBound == cuisine.startIndex
        }
    }

    /// True once the lookup for what is typed has come back with nothing to suggest.
    var findsNothing: Bool {
        matches?.query == trimmedQuery && trimmedQuery.count >= ListsService.minimumSearchLength
            && suggestedCuisine == nil && matchingPlaces.isEmpty && matchingLists.isEmpty
    }

    /// Finds the places to suggest for what is typed so far.
    func findMatches() async {
        let text = trimmedQuery
        guard !text.isEmpty else {
            matches = nil
            return
        }
        do {
            let found = try await service.search(text, near: near)
            guard text == trimmedQuery else { return }
            matches = ExploreSearchResult(query: text, places: found)
            searchFailed = false
        } catch {
            // The matches that were showing stay. A lookup cancelled by the next character isn't a failure.
            if !Task.isCancelled && text == trimmedQuery { searchFailed = true }
        }
    }

    /// Runs the typed query.
    func submit() async -> Bool {
        await search(for: trimmedQuery)
    }

    /// Shows every place whose name or cuisine matches `text` on the map, and remembers the search.
    ///
    /// - Returns: False if `text` is too short to search for, the search failed, or the user moved on before it
    ///   came back.
    func search(for text: String) async -> Bool {
        guard text.count >= ListsService.minimumSearchLength else { return false }
        searchRun += 1
        let run = searchRun
        let found = try? await service.search(text, near: near)
        guard run == searchRun else { return false }
        guard let found else {
            searchFailed = true
            return false
        }
        searchFailed = false
        remember(text)
        searchResult = ExploreSearchResult(query: text, places: found)
        return true
    }

    func remember(_ text: String) {
        recentSearches.removeAll { $0.localizedCaseInsensitiveCompare(text) == .orderedSame }
        recentSearches.insert(text, at: 0)
        recentSearches = Array(recentSearches.prefix(Self.recentLimit))
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func clearSearch() {
        query = ""
    }
}
