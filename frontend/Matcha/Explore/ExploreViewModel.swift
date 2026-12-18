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
    private(set) var matchingPlaces: [ListPlace] = []
    private(set) var recentSearches: [String]
    private(set) var searchResult: ExploreSearchResult?
    var query = "" {
        didSet {
            guard query != oldValue else { return }
            searchRun += 1
            // Clearing the field of a search that ran takes its pins off the map too.
            if query.isEmpty && searchResult != nil { clearSearch() }
        }
    }

    private let service: ListsService
    private let defaults: UserDefaults
    private var near: CLLocationCoordinate2D?
    /// The query `matchingPlaces` was found for.
    private var matchedQuery: String?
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
            if phase != .loaded { phase = .failed }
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
    func pins() -> [ListPlace] {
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

    /// False until something is typed, which is when recent searches show.
    var hasQuery: Bool {
        !trimmedQuery.isEmpty
    }

    /// True once the lookup for what is typed has come back with nothing to suggest.
    var findsNothing: Bool {
        matchedQuery == trimmedQuery && trimmedQuery.count >= ListsService.minimumSearchLength
            && suggestedCuisine == nil && matchingPlaces.isEmpty && matchingLists.isEmpty
    }

    /// Finds the places for what is typed so far.
    func search() async {
        let text = trimmedQuery
        guard !text.isEmpty else {
            matchingPlaces = []
            matchedQuery = nil
            return
        }
        // A lookup that fails or is cancelled leaves the matches that were showing.
        guard let found = try? await service.search(text, near: near), text == trimmedQuery else { return }
        matchingPlaces = found
        matchedQuery = text
    }

    /// Runs the typed query: every place whose name or cuisine matches.
    ///
    /// - Returns: False if nothing was typed or the user moved on before the search came back.
    func submit() async -> Bool {
        await show(trimmedQuery)
    }

    /// Shows every place of `cuisine` on the map.
    func showCuisine(_ cuisine: String) async -> Bool {
        await show(cuisine)
    }

    /// A recent search runs again as it was typed.
    func runRecent(_ text: String) async -> Bool {
        query = text
        return await show(text)
    }

    private func show(_ text: String) async -> Bool {
        guard !text.isEmpty else { return false }
        remember(text)
        searchRun += 1
        let run = searchRun
        let found = (try? await service.search(text, near: near)) ?? []
        guard run == searchRun else { return false }
        searchResult = ExploreSearchResult(title: text, places: found)
        return true
    }

    func remember(_ text: String) {
        recentSearches.removeAll { $0.localizedCaseInsensitiveCompare(text) == .orderedSame }
        recentSearches.insert(text, at: 0)
        recentSearches = Array(recentSearches.prefix(Self.recentLimit))
        defaults.set(recentSearches, forKey: Self.recentSearchesKey)
    }

    func clearSearch() {
        searchRun += 1
        searchResult = nil
        query = ""
        matchingPlaces = []
        matchedQuery = nil
    }
}
