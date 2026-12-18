//
//  TasteEmptyState.swift
//  Matcha
//

import SwiftUI

/// Shown under Your taste until the user has liked or saved a place.
struct TasteEmptyState: View {
    @Environment(\.selectedTab) private var selectedTab

    var body: some View {
        VStack(alignment: .leading, spacing: .space400) {
            Text(
                "Like or save a few places and the cuisines you love most will show up here.",
                comment: "Profile: shown under Your taste before the user has liked or saved any place"
            )
            .font(.matchaBody)
            .foregroundStyle(.v2Text2)
            Button {
                selectedTab.wrappedValue = .home
            } label: {
                Text(
                    "Start swiping",
                    comment: "Profile: button under the empty Your taste section that switches to Home"
                )
            }
            .buttonStyle(.matchaSecondary)
        }
        .padding(.space500)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.v2Subtle, in: .rect(cornerRadius: .radius600))
    }
}

#Preview("Light") {
    TasteEmptyState()
        .padding(.space600)
        .background(.v2Bg)
}

#Preview("Dark") {
    TasteEmptyState()
        .padding(.space600)
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
