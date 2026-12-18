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
            VStack(alignment: .leading, spacing: .space050) {
                Text(verbatim: result.title)
                    .font(.matchaTitle)
                    .foregroundStyle(.v2Text)
                    .accessibilityAddTraits(.isHeader)
                Text("\(result.places.count) places", comment: "Explore search: how many places a search found")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(role: .close, action: onClose) {
                Label {
                    Text("Close search", comment: "Explore: button that clears the search shown on the map")
                } icon: {
                    Image(systemName: "xmark")
                }
                .labelStyle(.iconOnly)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)
            .tint(.v2Text)
        }
    }
}

#if DEBUG
    #Preview("Light") {
        ExploreSearchHeader(
            result: ExploreSearchResult(title: "Sushi", outcome: .success(Array(SampleData.lists[1].places.prefix(2)))),
            onClose: NoAction.run
        )
        .padding()
        .background(.v2Bg)
    }
#endif
