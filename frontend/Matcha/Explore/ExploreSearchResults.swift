//
//  ExploreSearchResults.swift
//  Matcha
//

import SwiftUI

/// The places a search found, listed in the sheet while the map shows them.
struct ExploreSearchResults: View {
    let result: ExploreSearchResult

    var body: some View {
        LazyVStack(alignment: .leading, spacing: .space400) {
            if result.isFailed {
                SearchFailedView()
            } else if result.places.isEmpty {
                ContentUnavailableView.search(text: result.title)
            }
            ForEach(result.places) { place in
                NavigationLink(value: RestaurantRoute(restaurantID: place.restaurantID)) {
                    SearchResultRow(
                        title: Text(verbatim: place.name),
                        subtitle: Text(verbatim: place.metaLine)
                            .accessibilityLabel(Text(verbatim: place.spokenMetaLine))
                    ) {
                        ListPhoto(url: place.photos.first, showsIcon: false)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, .screenMargin)
    }
}
