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
            VStack(alignment: .leading, spacing: .space050) {
                Text(verbatim: list.title)
                    .font(.matchaTitleSmall)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                Text("\(list.places.count) places", comment: "List card: how many places the list has")
                    .font(.matchaCaption)
            }
            .foregroundStyle(.white)
            .padding(.space300)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { PhotoScrim() }
        }
        .background { ListPhoto(url: list.cover, size: .medium) }
        .clipShape(.rect(cornerRadius: .radius500))
        .contentShape(.rect(cornerRadius: .radius500))
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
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
#endif
