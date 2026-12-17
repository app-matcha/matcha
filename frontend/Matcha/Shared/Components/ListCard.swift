//
//  ListCard.swift
//  Matcha
//

import SwiftUI

/// A list as a photo card with its name on the photo.
struct ListCard: View {
    let list: PlaceList

    var body: some View {
        Color.clear
            .aspectRatio(3 / 2, contentMode: .fit)
            .overlay {
                Image(list.cover)
                    .resizable()
                    .scaledToFill()
            }
            .overlay(PhotoScrim())
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: list.title)
                        .font(.matchaTitleSmall)
                        .lineLimit(2)
                    Text("\(list.places.count) places", comment: "List card: how many places the list has")
                        .font(.matchaCaption)
                }
                .foregroundStyle(.white)
                .padding(14)
            }
            .clipShape(.rect(cornerRadius: 20))
            .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    ListCard(list: SampleData.lists[2])
        .frame(width: 260)
        .padding()
        .background(.v2Bg)
}

#Preview("AX3") {
    ListCard(list: SampleData.lists[2])
        .frame(width: 260)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
