//
//  ExploreSearchResults.swift
//  Matcha
//

import SwiftUI

/// The places a search found, listed in the sheet while the map shows them.
struct ExploreSearchResults: View {
    let result: ExploreSearchResult

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            if result.places.isEmpty {
                ContentUnavailableView.search(text: result.title)
            }
            ForEach(result.places) { place in
                NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
                    SearchResultRow(title: Text(verbatim: place.name), subtitle: Text(verbatim: place.metaLine)) {
                        if let photo = place.photos.first {
                            Image(photo).resizable().scaledToFill()
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, .screenMargin)
    }
}
