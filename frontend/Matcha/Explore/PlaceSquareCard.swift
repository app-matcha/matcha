//
//  PlaceSquareCard.swift
//  Matcha
//

import SwiftUI

/// A place in an Explore shelf: a square photo, its name and what it serves.
struct PlaceSquareCard: View {
    let place: ListPlace

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.v2Subtle
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let photo = place.photos.first {
                        Image(photo)
                            .resizable()
                            .scaledToFill()
                    }
                }
                .clipShape(.rect(cornerRadius: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: place.name)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                Text(verbatim: place.metaLine)
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}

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
