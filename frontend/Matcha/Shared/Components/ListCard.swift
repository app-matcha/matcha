//
//  ListCard.swift
//  Matcha
//

import SwiftUI

/// A list as a photo card with its name on the photo.
struct ListCard: View {
    let list: PlaceList

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // NOTE: the text sets the height once it's taller than the photo's 3:2, so large text never gets cut off.
        ZStack(alignment: .bottomLeading) {
            Color.clear
                .aspectRatio(3 / 2, contentMode: .fit)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: list.title)
                    .font(.matchaTitleSmall)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                Text("\(list.places.count) places", comment: "List card: how many places the list has")
                    .font(.matchaCaption)
            }
            .foregroundStyle(.white)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { PhotoScrim() }
        }
        .background { ListPhoto(url: list.cover, size: .medium) }
        .clipShape(.rect(cornerRadius: 20))
        .contentShape(.rect(cornerRadius: 20))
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
