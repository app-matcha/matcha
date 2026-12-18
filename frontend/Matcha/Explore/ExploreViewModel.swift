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

    static let recentSearchesKey = "exploreRecentSearches"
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
    var query = ""

    private let service: ListsService
    private let defaults: UserDefaults
    private var near: CLLocationCoordinate2D?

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

    /// The pins on the map: the search result or shelf being shown, otherwise every place.
    func pins() -> [ListPlace] {
        (searchResult?.places ?? places).filter { $0.coordinate != nil }
    }

    /// Shows a shelf's places on the map, like a search, after its See all. The shelf's name goes in the search
    /// field, so the field says what is showing and its clear button brings every list back.
    func showShelf(title: String, places: [ListPlace]) {
        query = title
        searchResult = ExploreSearchResult(title: title, places: places, isShelf: true)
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

    /// Finds the places for what is typed so far.
    func search() async {
        let text = trimmedQuery
        guard !text.isEmpty else {
            matchingPlaces = []
            return
        }
        let found = (try? await service.search(text, near: near)) ?? []
        if text == trimmedQuery { matchingPlaces = found }
    }

    /// Shows every place of `cuisine` on the map.
    func showCuisine(_ cuisine: String) async {
        remember(cuisine)
        let found = (try? await service.search(cuisine, near: near)) ?? []
        searchResult = ExploreSearchResult(title: cuisine, places: found)
    }

    /// Runs the typed query: every place whose name or cuisine matches.
    func submit() async {
        let text = trimmedQuery
        guard !text.isEmpty else { return }
        remember(text)
        let found = (try? await service.search(text, near: near)) ?? []
        searchResult = ExploreSearchResult(title: text, places: found)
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
    }
}
