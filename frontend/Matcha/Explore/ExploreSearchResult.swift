//
//  ExploreSearchResult.swift
//  Matcha
//

/// A search the user ran from Explore, shown as pins on the map and a list in the sheet.
nonisolated struct ExploreSearchResult: Sendable {
    let title: String
    let places: [ListPlace]
    /// True for a shelf opened with See all. Nothing is in the search field to clear then, so the list carries its
    /// own title and close button.
    var isShelf = false
}
