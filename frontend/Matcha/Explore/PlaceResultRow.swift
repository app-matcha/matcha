//
//  PlaceResultRow.swift
//  Matcha
//

import SwiftUI

/// A place as a row in Explore's search and shelf pages: its photo, name, and cuisine with price.
struct PlaceResultRow: View {
    let place: ListPlace

    var body: some View {
        SearchResultRow(
            title: Text(verbatim: place.name),
            subtitle: Text(verbatim: place.metaLine)
                .accessibilityLabel(Text(verbatim: place.spokenMetaLine))
        ) {
            ListPhoto(url: place.photos.first, showsIcon: false, size: .small)
        }
    }
}

#Preview("Light") {
    PlaceResultRow(place: SampleData.lists[1].places[0])
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    PlaceResultRow(place: SampleData.lists[1].places[0])
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
