//
//  ExploreSearchResult.swift
//  Matcha
//

/// A search the user ran from Explore, shown as pins on the map and a list in the sheet.
nonisolated struct ExploreSearchResult: Sendable {
    let title: String
    let places: [ListPlace]
    /// True when the search failed, as opposed to finding nothing.
    let isFailed: Bool

    init(title: String, outcome: Result<[ListPlace], any Error>) {
        self.title = title
        switch outcome {
        case .success(let places):
            self.places = places
            isFailed = false
        case .failure:
            places = []
            isFailed = true
        }
    }
}
