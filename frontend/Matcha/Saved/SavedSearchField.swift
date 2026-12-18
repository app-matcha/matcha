//
//  SavedSearchField.swift
//  Matcha
//

import SwiftUI

// NOTE: this lives in the content, not the navigation bar, so the Saved title sits as high as the other tab roots'.
struct SavedSearchField: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.v2Text2)
                .accessibilityHidden(true)
            TextField(
                String(localized: "Search saved places", comment: "Saved tab: search field prompt"),
                text: $text
            )
            .font(.matchaBody)
            .foregroundStyle(.v2Text)
            .submitLabel(.search)
            .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Label(
                        String(localized: "Clear search", comment: "Saved tab: button that empties the search field"),
                        systemImage: "xmark.circle.fill"
                    )
                    .labelStyle(.iconOnly)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                }
                .foregroundStyle(.v2Text3)
                .padding(.trailing, -12)
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .background(.v2Subtle, in: .capsule)
        .overlay(Capsule().stroke(.v2Line, lineWidth: 2))
    }
}

#Preview {
    @Previewable @State var text = ""
    SavedSearchField(text: $text)
        .padding(24)
        .background(.v2Bg)
}
