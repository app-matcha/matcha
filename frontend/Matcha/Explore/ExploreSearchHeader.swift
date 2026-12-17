//
//  ExploreSearchHeader.swift
//  Matcha
//

import SwiftUI

/// The sheet's header while a search shows on the map: what was searched, how many places, and a close button.
struct ExploreSearchHeader: View {
    let result: ExploreSearchResult
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: result.title)
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                    .accessibilityAddTraits(.isHeader)
                Text("\(result.places.count) places", comment: "Explore search: how many places a search found")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onClose) {
                Label {
                    Text("Close search", comment: "Explore: button that clears the search shown on the map")
                } icon: {
                    Image(systemName: "xmark")
                }
                .labelStyle(.iconOnly)
                .font(.matchaLabel)
                .foregroundStyle(.v2Text2)
                .frame(width: 32, height: 32)
                .background(.v2Subtle, in: .circle)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview("Light") {
    ExploreSearchHeader(
        result: ExploreSearchResult(title: "Sushi", places: Array(SampleData.lists[1].places.prefix(2)))
    ) {}
    .padding()
    .background(.v2Bg)
}
