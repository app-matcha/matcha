//
//  TasteChip.swift
//  Matcha
//

import SwiftUI

struct TasteChip: View {
    let category: FoodCategory
    let percent: Int
    let face: Color
    let text: Color

    @ScaledMetric(relativeTo: .footnote) private var minHeight = 36.0

    var body: some View {
        Text(
            "\(Text(category.title)) \(Double(percent) / 100, format: .percent)",
            comment: "Profile: taste chip; the values are a food category and its share, such as Pizza 32%"
        )
        .font(.matchaLabelSmall)
        .foregroundStyle(text)
        .padding(.horizontal, 16)
        .frame(minHeight: minHeight)
        .background(face, in: .capsule)
    }
}

#Preview("Light") {
    HStack {
        TasteChip(category: .pizza, percent: 32, face: .v2PrimaryTint, text: .v2PrimaryText)
        TasteChip(category: .ramen, percent: 18, face: .v2SkyTint, text: .v2SkyText)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        TasteChip(category: .pizza, percent: 32, face: .v2PrimaryTint, text: .v2PrimaryText)
        TasteChip(category: .ramen, percent: 18, face: .v2SkyTint, text: .v2SkyText)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
