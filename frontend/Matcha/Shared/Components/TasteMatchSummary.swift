//
//  TasteMatchSummary.swift
//  Matcha
//

import SwiftUI

struct TasteMatchSummary: View {
    let percent: Int
    let title: Text
    let message: Text
    var isLarge = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: .space400))
            : AnyLayout(HStackLayout(spacing: .space400))
        layout {
            TasteRing(percent: percent, size: isLarge ? .large : .small)
            VStack(alignment: .leading, spacing: .space100) {
                title
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                message
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.space400)
        .background(.v2Surface, in: .rect(cornerRadius: .radius500))
        .overlay { RoundedRectangle(cornerRadius: .radius500).strokeBorder(.v2Line, lineWidth: 2) }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    VStack {
        TasteMatchSummary(
            percent: 93,
            title: Text("93% your taste"),
            message: Text("You liked 3 pizza spots and often save places in Graça.")
        )
        TasteMatchSummary(
            percent: 93,
            title: Text("A strong match"),
            message: Text("Based only on what you do in Matcha. Never shared with restaurants."),
            isLarge: true
        )
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        TasteMatchSummary(
            percent: 93,
            title: Text("93% your taste"),
            message: Text("You liked 3 pizza spots and often save places in Graça.")
        )
        TasteMatchSummary(
            percent: 93,
            title: Text("A strong match"),
            message: Text("Based only on what you do in Matcha. Never shared with restaurants."),
            isLarge: true
        )
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ScrollView {
        TasteMatchSummary(
            percent: 93,
            title: Text("93% your taste"),
            message: Text("You liked 3 pizza spots and often save places in Graça.")
        )
        .padding()
    }
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
