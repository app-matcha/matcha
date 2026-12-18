//
//  ExploreSearchResults.swift
//  Matcha
//

import SwiftUI

/// The places a search found, listed in the sheet while the map shows them.
struct ExploreSearchResults: View {
    let result: ExploreSearchResult

    var body: some View {
        if result.places.isEmpty {
            ContentUnavailableView.search(text: result.query)
        } else {
            PlaceResultList(places: result.places)
        }
    }
}
