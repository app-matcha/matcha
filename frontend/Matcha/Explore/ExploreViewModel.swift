//
//  ExploreViewModel.swift
//  Matcha
//

import Foundation

@MainActor @Observable final class ExploreViewModel {
    static let recentSearchesKey = "exploreRecentSearches"
    private static let recentLimit = 5

    private(set) var lists: [PlaceList]
    private(set) var visits: [Restaurant.ID: Date]
    /// Every place on any list, once, in list order.
    private(set) var places: [ListPlace]
    private(set) var hot: [ListPlace]
    private(set) var new: [ListPlace]
    private(set) var recentSearches: [String]
    private(set) var searchResult: ExploreSearchResult?
    var filter: ExploreFilter = .all
    var query = ""

    private let defaults: UserDefaults

    init(service: ListsService = .init(), defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let lists = service.lists()
        self.lists = lists
        visits = service.visits()
        var seen = Set<Restaurant.ID>()
        let places = lists.flatMap(\.places).filter { seen.insert($0.restaurantID).inserted }
        self.places = places
        hot = service.hotIDs().compactMap { id in places.first { $0.restaurantID == id } }
        new = service.newIDs().compactMap { id in places.first { $0.restaurantID == id } }
        recentSearches = defaults.stringArray(forKey: Self.recentSearchesKey) ?? []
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

    /// The pins on the map: the search result while there is one, otherwise the places the filter keeps.
    func pins(savedIDs: [Restaurant.ID]) -> [ListPlace] {
        let shown: [ListPlace]
        if let searchResult {
            shown = searchResult.places
        } else {
            switch filter {
            case .all: shown = places
            case .hot: shown = hot
            case .new: shown = new
            case .saved: shown = places.filter { savedIDs.contains($0.restaurantID) }
            }
        }
        return shown.filter { $0.coordinate != nil }
    }

    // MARK: - Search

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The cuisine word the query starts, such as "Seafood" for "sea", offered as "every place of that kind".
    var suggestedCuisine: String? {
        guard !trimmedQuery.isEmpty else { return nil }
        let words = places.flatMap { $0.cuisine.components(separatedBy: " · ") }
        var seen = Set<String>()
        let cuisines = words.filter { seen.insert($0).inserted }
        return cuisines.first { cuisine in
            cuisine.localizedStandardRange(of: trimmedQuery)?.lowerBound == cuisine.startIndex
        }
    }

    var matchingPlaces: [ListPlace] {
        guard !trimmedQuery.isEmpty else { return [] }
        return places.filter {
            $0.name.localizedStandardContains(trimmedQuery) || $0.cuisine.localizedStandardContains(trimmedQuery)
        }
    }

    var matchingLists: [PlaceList] {
        guard !trimmedQuery.isEmpty else { return [] }
        return lists.filter { $0.title.localizedStandardContains(trimmedQuery) }
    }

    /// Shows every place of `cuisine` on the map.
    func showCuisine(_ cuisine: String) {
        remember(cuisine)
        searchResult = ExploreSearchResult(
            title: cuisine,
            places: places.filter { $0.cuisine.localizedStandardContains(cuisine) }
        )
    }

    /// Runs the typed query: every place whose name or cuisine matches.
    func submit() {
        let text = trimmedQuery
        guard !text.isEmpty else { return }
        remember(text)
        searchResult = ExploreSearchResult(title: text, places: matchingPlaces)
    }

    /// A recent search runs again as it was typed.
    func runRecent(_ text: String) {
        query = text
        submit()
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
    }
}
