//
//  ExploreSearchResults.swift
//  Matcha
//

import SwiftUI

/// The places a search found, listed in the sheet while the map shows them.
struct ExploreSearchResults: View {
    let result: ExploreSearchResult
    /// Called when a shelf's close button is tapped.
    let onClose: () -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            if result.isShelf {
                ExploreShelfHeader(title: result.title, onClose: onClose)
            }
            if result.places.isEmpty {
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
