//
//  ScreenHeader.swift
//  Matcha
//

import SwiftUI

struct ScreenHeader: View {
    let title: LocalizedStringResource
    let leaves: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // NOTE: At accessibility sizes the pill leaves too little width, so the title would break mid-word.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        layout {
            Text(title)
                .font(.matchaTitle)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            PointsPill(leaves: leaves)
        }
    }
}

#Preview("Light") {
    VStack {
        ScreenHeader(title: "Saved", leaves: 1250)
        ScreenHeader(title: "Rewards", leaves: 320)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        ScreenHeader(title: "Saved", leaves: 1250)
        ScreenHeader(title: "Rewards", leaves: 320)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ScreenHeader(title: "Saved", leaves: 1250)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
