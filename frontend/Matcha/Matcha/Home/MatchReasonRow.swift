//
//  MatchReasonRow.swift
//  Matcha
//

import SwiftUI

struct MatchReasonRow: View {
    let kind: MatchReason.Kind
    let text: Text

    var body: some View {
        Label {
            text
                .font(.matchaLabel)
                .foregroundStyle(.v2Text)
        } icon: {
            Image(systemName: symbol.name)
                .foregroundStyle(symbol.color)
        }
    }

    private var symbol: (name: String, color: Color) {
        switch kind {
        case .liked: ("heart.fill", .v2Primary)
        case .price: ("wallet.bifold.fill", .v2Butter)
        case .distance: ("mappin", .v2Sky)
        case .dietary: ("leaf.fill", .v2Matcha)
        case .openUntil: ("clock.fill", .v2Tangerine)
        }
    }
}

#Preview("Light") {
    VStack(alignment: .leading) {
        MatchReasonRow(kind: .liked, text: Text(verbatim: "You liked 4 ramen spots this month"))
        MatchReasonRow(kind: .price, text: Text(verbatim: "Same price range as your saves"))
        MatchReasonRow(kind: .distance, text: Text(verbatim: "12-minute walk from you"))
        MatchReasonRow(kind: .dietary, text: Text(verbatim: "Vegetarian options, like your filters"))
        MatchReasonRow(kind: .openUntil, text: Text(verbatim: "Open till 23:00"))
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack(alignment: .leading) {
        MatchReasonRow(kind: .liked, text: Text(verbatim: "You liked 4 ramen spots this month"))
        MatchReasonRow(kind: .openUntil, text: Text(verbatim: "Open till 23:00"))
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
