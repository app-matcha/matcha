//
//  PlaceSquareCard.swift
//  Matcha
//

import SwiftUI

/// A place in an Explore shelf: a square photo, its name and what it serves.
struct PlaceSquareCard: View {
    let place: ListPlace

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: .space200) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay { ListPhoto(url: place.photos.first, size: .medium) }
                .clipShape(.rect(cornerRadius: .radius500))
                .contentShape(.rect(cornerRadius: .radius500))
            VStack(alignment: .leading, spacing: .space050) {
                Text(verbatim: place.name)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                Text(verbatim: place.metaLine)
                    .accessibilityLabel(Text(verbatim: place.spokenMetaLine))
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
    #Preview("Light") {
        PlaceSquareCard(place: SampleData.lists[0].places[0])
            .frame(width: 170)
            .padding()
            .background(.v2Bg)
    }

    #Preview("AX3") {
        PlaceSquareCard(place: SampleData.lists[0].places[0])
            .frame(width: 170)
            .padding()
            .background(.v2Bg)
            .dynamicTypeSize(.accessibility3)
    }
#endif
