//
//  Font+Matcha.swift
//  Matcha
//

import SwiftUI

nonisolated extension Font {
    // NOTE: .weight(.black) on the variable Nunito stops at ExtraBold (800); the named Black instance is 900.
    static let matchaDisplay = Font.custom("Nunito-Black", size: 40, relativeTo: .largeTitle)
    /// The big number beside a place on a ranked list.
    static let matchaRank = Font.custom("Nunito-Black", size: 64, relativeTo: .largeTitle)
    static let matchaTitle = Font.custom("Nunito-Black", size: 28, relativeTo: .title)
    static let matchaHeadline = Font.custom("Nunito-Black", size: 22, relativeTo: .title2)
    static let matchaSection = Font.custom("Nunito-Black", size: 20, relativeTo: .title3)
    static let matchaButton = Font.custom("Nunito-Black", size: 19, relativeTo: .headline)
    static let matchaTitleSmall = Font.custom("Nunito-Black", size: 17, relativeTo: .headline)
    /// A list's opening line, between body and title.
    static let matchaLede = Font.custom("Nunito", size: 20, relativeTo: .title3).weight(.bold)
    static let matchaBodyStrong = Font.custom("Nunito", size: 17, relativeTo: .body).weight(.heavy)
    static let matchaBody = Font.custom("Nunito", size: 16, relativeTo: .callout).weight(.bold)
    static let matchaLabel = Font.custom("Nunito", size: 15, relativeTo: .subheadline).weight(.heavy)
    static let matchaLabelSmall = Font.custom("Nunito", size: 14, relativeTo: .footnote).weight(.heavy)
    static let matchaCaption = Font.custom("Nunito", size: 13, relativeTo: .caption).weight(.bold)
    // NOTE: Font carries no case or tracking, so callers add .textCase(.uppercase) and .tracking (+0.12em).
    static let matchaKicker = Font.custom("Nunito-Black", size: 12, relativeTo: .caption2)
}

private struct TypeScaleSpecimen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: "Display 40").font(.matchaDisplay)
                Text(verbatim: "Title 28").font(.matchaTitle)
                Text(verbatim: "Headline 22").font(.matchaHeadline)
                Text(verbatim: "Section 20").font(.matchaSection)
                Text(verbatim: "Button 19").font(.matchaButton)
                Text(verbatim: "Title small 17").font(.matchaTitleSmall)
                Text(verbatim: "Body strong 17").font(.matchaBodyStrong)
                Text(verbatim: "Body 16").font(.matchaBody)
                Text(verbatim: "Label 15").font(.matchaLabel)
                Text(verbatim: "Label small 14").font(.matchaLabelSmall)
                Text(verbatim: "Caption 13").font(.matchaCaption)
                Text(verbatim: "Kicker 12").font(.matchaKicker).textCase(.uppercase).tracking(1.4)
                Text(verbatim: "Weights 700 800 900").font(.matchaBody)
                Text(verbatim: "Weights 700 800 900").font(.matchaBodyStrong)
                Text(verbatim: "Weights 700 800 900").font(.matchaTitleSmall)
            }
            .foregroundStyle(.v2Text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .background(.v2Bg)
    }
}

#Preview("Light") {
    TypeScaleSpecimen()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    TypeScaleSpecimen()
        .preferredColorScheme(.dark)
}
