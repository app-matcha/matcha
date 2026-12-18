//
//  ExploreSearchResult.swift
//  Matcha
//

/// A search the user ran from Explore, shown as pins on the map and a list in the sheet.
nonisolated struct ExploreSearchResult: Sendable {
    let title: String
    let places: [ListPlace]
    /// True for a shelf opened with See all, whose name stands in the search field without having been searched.
    var isShelf = false
}
