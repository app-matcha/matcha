//
//  StickerTitle.swift
//  Matcha
//

import SwiftUI

/// A list's name on a pink ribbon, under a newly earned badge.
struct StickerTitle: View {
    let title: String

    var body: some View {
        Text(verbatim: title)
            .font(.matchaHeadline)
            .foregroundStyle(.v2On)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            .padding(.vertical, 10)
            .background {
                RibbonShape()
                    .fill(.v2PrimaryLip)
                    .offset(y: 5)
                RibbonShape()
                    .fill(.v2Primary)
            }
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview("Light") {
    VStack(spacing: 24) {
        StickerTitle(title: "Top 5 Asian in Lisbon")
        StickerTitle(title: "Tasting menus for a big night")
            .frame(maxWidth: 260)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("AX3") {
    StickerTitle(title: "Príncipe Real, table by table")
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
