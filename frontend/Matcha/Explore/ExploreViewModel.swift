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
    private(set) var recentSearches: [String]

    /// The search that ran, which the map and the lowered sheet show.
    private(set) var searchResult: ExploreSearchResult?
    var query = "" {
        didSet {
            if query.isEmpty {
                searchResult = nil
                matches = nil
            }
        }
    }

    private let service: any ListsService
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "explore")
    private var near: CLLocationCoordinate2D?

    /// What was found for the query as it was typed, offered under the field.
    private var matches: ExploreSearchResult?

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

    /// The pins on the map: the search result being shown, otherwise every place.
    var pins: [ListPlace] {
        (searchResult?.places ?? places).filter { $0.coordinate != nil }
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var hasQuery: Bool {
        !trimmedQuery.isEmpty
    }

    /// True while what is typed isn't the search that ran, which is when the suggestions show.
    var hasUnrunQuery: Bool {
        hasQuery && searchResult?.title != trimmedQuery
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

    /// True when the lookup for what is typed failed, as opposed to finding nothing.
    var isSearchFailed: Bool {
        matches?.title == trimmedQuery && matches?.isFailed == true
    }

    /// True once the lookup for what is typed has come back with nothing to suggest.
    var findsNothing: Bool {
        matches?.title == trimmedQuery && !isSearchFailed
            && trimmedQuery.count >= LiveListsService.minimumSearchLength
            && suggestedCuisine == nil && matchingPlaces.isEmpty && matchingLists.isEmpty
    }

    static let recentSearchesKey = "exploreRecentSearches"
    private static let recentLimit = 5

    /// Loads the shelves, the lists and the saved places. If any fails, a screen already loaded keeps what it shows,
    /// and one that isn't shows the error with Try Again.
    func load(near: CLLocationCoordinate2D? = nil) async {
        self.near = near
        if phase == .failed { phase = .loading }
        do {
            // NOTE: the service isn't Sendable, so each request reaches it through a method of this main-actor class
            // rather than straight from its child task.
            async let shelvesRequest = loadShelves(near: near)
            async let listsRequest = loadLists()
            async let savedRequest = loadSaved()
            let (shelves, lists, saved) = try await (shelvesRequest, listsRequest, savedRequest)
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

    private func loadShelves(near: CLLocationCoordinate2D?) async throws -> Shelves {
        try await service.shelves(near: near)
    }

    private func loadLists() async throws -> [PlaceList] {
        try await service.lists()
    }

    private func loadSaved() async throws -> [ListPlace] {
        try await service.saved()
    }

    func list(id: PlaceList.ID) -> PlaceList? {
        lists.first { $0.id == id }
    }

    func progress(of list: PlaceList) -> ListProgress {
        ListProgress(list: list, visits: visits)
    }

    func places(on shelf: ShelfRoute) -> [ListPlace] {
        switch shelf {
        case .hot: hot
        case .new: new
        }
    }

    /// Finds the places to suggest for what is typed so far.
    func findMatches() async {
        let text = trimmedQuery
        guard !text.isEmpty else {
            matches = nil
            return
        }
        // The suggestions come back on screen with what they already found.
        if let matches, matches.title == text, !matches.isFailed { return }
        let found = await found(for: text)
        // A lookup cancelled by the next character isn't a failure.
        guard text == trimmedQuery, !Task.isCancelled else { return }
        matches = ExploreSearchResult(title: text, outcome: found)
    }

    /// Puts `text` in the field and shows every place whose name or cuisine matches it on the map. A search that
    /// fails shows as failed; one that finds places is remembered.
    ///
    /// - Returns: False if `text` is too short to search for, or the field changed before the search came back.
    func search(for text: String) async -> Bool {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count >= LiveListsService.minimumSearchLength else { return false }
        query = text
        let found = await found(for: text)
        guard text == trimmedQuery else { return false }
        let result = ExploreSearchResult(title: text, outcome: found)
        if !result.isFailed { remember(text) }
        searchResult = result
        return true
    }

    private func found(for text: String) async -> Result<[ListPlace], any Error> {
        do {
            return .success(try await service.search(text, near: near))
        } catch {
            logger.error("Couldn’t search Explore: \(error.localizedDescription)")
            return .failure(error)
        }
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

    enum Phase {
        case loading, failed, loaded
    }
}
