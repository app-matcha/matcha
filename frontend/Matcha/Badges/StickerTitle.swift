//
//  StickerTitle.swift
//  Matcha
//

import SwiftUI

/// A list's name as a pink sticker under a newly earned badge: a white outline on a darker pink edge.
struct StickerTitle: View {
    let title: String

    @ScaledMetric(relativeTo: .title) private var outline = 4.5
    @ScaledMetric(relativeTo: .title) private var depth = 4.0

    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { step in
                label.foregroundStyle(.v2PrimaryLip)
                    .offset(offset(step, radius: outline))
                    .offset(y: depth)
            }
            ForEach(0..<16, id: \.self) { step in
                label.foregroundStyle(.white)
                    .offset(offset(step, radius: outline))
            }
            label.foregroundStyle(.v2Primary)
        }
        .compositingGroup()
        .shadow(color: .v2PrimaryLip.opacity(0.25), radius: 8, y: 10)
        .padding(outline)
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityAddTraits(.isHeader)
    }

    private var label: some View {
        Text(verbatim: title)
            .font(.matchaTitle)
            .tracking(0.2)
            .multilineTextAlignment(.center)
    }

    private func offset(_ step: Int, radius: Double) -> CGSize {
        let angle = Double(step) / 16 * 2 * .pi
        return CGSize(width: cos(angle) * radius, height: sin(angle) * radius)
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

#Preview("Dark") {
    StickerTitle(title: "Top 5 Asian in Lisbon")
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    StickerTitle(title: "Príncipe Real, table by table")
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
