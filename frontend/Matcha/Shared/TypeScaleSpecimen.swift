//
//  TypeScaleSpecimen.swift
//  Matcha
//

import SwiftUI

struct TypeScaleSpecimen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .space200) {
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
