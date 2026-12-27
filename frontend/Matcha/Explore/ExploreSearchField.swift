//
//  ExploreSearchField.swift
//  Matcha
//

import SwiftUI

/// The search field at the top of Explore, with a close button beside it while the search page is open.
struct ExploreSearchField: View {
    @Binding var text: String
    @Binding var isFocused: Bool
    let isSearchOpen: Bool
    let onSubmit: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            SystemSearchBar(
                text: $text,
                isFocused: $isFocused,
                prompt: String(localized: "Search restaurants", comment: "Explore: placeholder of the search field"),
                onSubmit: onSubmit
            )
            if isSearchOpen {
                Button(role: .close, action: onClose)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                    .padding(.trailing, .space200)
                    .transition(.opacity)
            }
        }
        // NOTE: the system bar insets its field by 8 points on each side; this lines the field up with the sheet's
        // content.
        .padding(.horizontal, .screenMargin - .space200)
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var text = ""
        @Previewable @State var isFocused = false
        ExploreSearchField(
            text: $text, isFocused: $isFocused, isSearchOpen: true, onSubmit: NoAction.run, onClose: NoAction.run
        )
        .background(.v2Bg)
    }

    #Preview("Dark") {
        @Previewable @State var text = "Seafood"
        @Previewable @State var isFocused = false
        ExploreSearchField(
            text: $text, isFocused: $isFocused, isSearchOpen: false, onSubmit: NoAction.run, onClose: NoAction.run
        )
        .background(.v2Bg)
        .preferredColorScheme(.dark)
    }
#endif
