//
//  TasteChip.swift
//  Matcha
//

import SwiftUI

struct TasteChip: View {
    let share: TasteShare
    let face: Color
    let text: Color

    @ScaledMetric(relativeTo: .footnote) private var minHeight = 36.0

    var body: some View {
        Text(
            "\(share.label) \(Double(share.percent) / 100, format: .percent)",
            comment: "Profile: taste chip; the values are a cuisine and its share of liked and saved places"
        )
        .font(.matchaLabelSmall)
        .foregroundStyle(text)
        .padding(.horizontal, .space400)
        .frame(minHeight: minHeight)
        .background(face, in: .capsule)
    }
}

#Preview("Light") {
    HStack {
        TasteChip(share: TasteShare(label: "Pizza", percent: 32), face: .v2PrimaryTint, text: .v2PrimaryText)
        TasteChip(share: TasteShare(label: "Ramen", percent: 18), face: .v2SkyTint, text: .v2SkyText)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        TasteChip(share: TasteShare(label: "Pizza", percent: 32), face: .v2PrimaryTint, text: .v2PrimaryText)
        TasteChip(share: TasteShare(label: "Ramen", percent: 18), face: .v2SkyTint, text: .v2SkyText)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
