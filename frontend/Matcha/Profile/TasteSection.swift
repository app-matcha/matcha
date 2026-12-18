//
//  TasteSection.swift
//  Matcha
//

import SwiftUI

struct TasteSection: View {
    let shares: [TasteShare]

    private let chipColors: [(face: Color, text: Color)] = [
        (.v2PrimaryTint, .v2PrimaryText),
        (.v2SkyTint, .v2SkyText),
        (.v2MatchaTint, .v2MatchaText),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: .space400) {
            SectionHeader(
                title: LocalizedStringResource(
                    "Your taste",
                    comment: "Profile: section title above the taste chips"
                ))
            if shares.isEmpty {
                TasteEmptyState()
            } else {
                FlowLayout {
                    ForEach(shares.indices, id: \.self) { index in
                        let colors = chipColors[index % chipColors.count]
                        TasteChip(share: shares[index], face: colors.face, text: colors.text)
                    }
                }
            }
        }
    }
}

#Preview("Light") {
    TasteSection(shares: [TasteShare(label: "Pizza", percent: 60), TasteShare(label: "Sushi", percent: 40)])
        .padding(.space600)
        .background(.v2Bg)
}

#Preview("Empty, dark") {
    TasteSection(shares: [])
        .padding(.space600)
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
