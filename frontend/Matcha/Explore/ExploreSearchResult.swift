//
//  ExploreSearchResult.swift
//  Matcha
//

/// A search the user ran from Explore, shown as pins on the map and a list in the sheet.
nonisolated struct ExploreSearchResult: Sendable {
    let title: String
    let places: [ListPlace]
}
