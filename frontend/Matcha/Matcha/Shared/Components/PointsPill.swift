//
//  PointsPill.swift
//  Matcha
//

import SwiftUI

struct PointsPill: View {
    let leaves: Int

    @Environment(\.isOnPhoto) private var isOnPhoto

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(.v2Matcha)
            Text(leaves, format: .number)
                .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2MatchaText)
        }
        .font(.matchaButton)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(leaves) leaves")
    }
}

#Preview("Light") {
    VStack {
        PointsPill(leaves: 1250)
        GlassPill { PointsPill(leaves: 1250) }
            .background(.v2Butter)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        PointsPill(leaves: 1250)
        GlassPill { PointsPill(leaves: 1250) }
            .background(.v2Butter)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    VStack {
        PointsPill(leaves: 1250)
        GlassPill { PointsPill(leaves: 1250) }
            .background(.v2Butter)
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
