//
//  StatColumn.swift
//  Matcha
//

import SwiftUI

struct StatColumn: View {
    let value: Int
    let label: LocalizedStringResource
    var valueColor: Color = .v2Text

    var body: some View {
        VStack(spacing: .space050) {
            Text(value, format: .number)
                .font(.matchaHeadline)
                .foregroundStyle(valueColor)
            Text(label)
                .font(.matchaCaption)
                .foregroundStyle(.v2Text2)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    HStack {
        StatColumn(value: 48, label: "liked")
        StatColumn(value: 1250, label: "leaves", valueColor: .v2MatchaText)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        StatColumn(value: 48, label: "liked")
        StatColumn(value: 1250, label: "leaves", valueColor: .v2MatchaText)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
