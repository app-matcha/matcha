//
//  ShelfPageView.swift
//  Matcha
//

import SwiftUI

/// Every place on one of Explore's shelves, opened with See all.
struct ShelfPageView: View {
    let route: ShelfRoute
    let places: [ListPlace]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                ForEach(places) { place in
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
            .padding(.vertical, 8)
        }
        .background(.v2Bg)
        .navigationTitle(Text(route.title))
    }
}

#Preview("Light") {
    NavigationStack {
        ShelfPageView(route: .hot, places: SampleData.lists[1].places)
    }
}

#Preview("Dark") {
    NavigationStack {
        ShelfPageView(route: .new, places: SampleData.lists[1].places)
    }
    .preferredColorScheme(.dark)
}
