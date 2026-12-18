//
//  ExploreSearchResults.swift
//  Matcha
//

import SwiftUI

/// The places a search found, listed in the sheet while the map shows them.
struct ExploreSearchResults: View {
    let result: ExploreSearchResult

    var body: some View {
        if result.isFailed {
            SearchFailedView()
        } else if result.places.isEmpty {
            ContentUnavailableView.search(text: result.title)
        } else {
            PlaceResultList(places: result.places)
        }
    }
}
