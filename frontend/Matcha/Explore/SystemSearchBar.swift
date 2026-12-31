//
//  SystemSearchBar.swift
//  Matcha
//

import SwiftUI
import UIKit

/// The system search bar as a view, for Explore's field, which floats over the map.
///
/// NOTE: `searchable` doesn't fit here. It only puts the bar in a navigation bar or toolbar, and closing it clears
/// the text, while Explore keeps the search that ran in the field.
struct SystemSearchBar: UIViewRepresentable {
    @Binding var text: String
    /// True while the field is being typed in; setting it false lowers the keyboard.
    @Binding var isFocused: Bool
    let prompt: String
    let onSubmit: () -> Void

    func makeUIView(context: Context) -> UISearchBar {
        let searchBar = UISearchBar()
        // NOTE: the default style draws a grey strip behind the field; minimal keeps just the glass field.
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = prompt
        searchBar.returnKeyType = .search
        searchBar.autocorrectionType = .no
        searchBar.searchTextField.adjustsFontForContentSizeCategory = true
        searchBar.delegate = context.coordinator
        searchBar.setContentHuggingPriority(.defaultHigh, for: .vertical)
        return searchBar
    }

    func updateUIView(_ searchBar: UISearchBar, context: Context) {
        context.coordinator.parent = self
        if searchBar.text != text { searchBar.text = text }
        if searchBar.placeholder != prompt { searchBar.placeholder = prompt }
        if !isFocused, searchBar.isFirstResponder { context.coordinator.lowerKeyboard(of: searchBar) }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISearchBar, context _: Context) -> CGSize? {
        // NOTE: the bar has no width of its own to offer.
        guard let width = proposal.width, width.isFinite else { return nil }
        let fitting = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: fitting.height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    @MainActor
    final class Coordinator: NSObject, UISearchBarDelegate {
        var parent: SystemSearchBar

        init(parent: SystemSearchBar) {
            self.parent = parent
        }

        /// Lowers the keyboard once SwiftUI has finished the update that asked for it.
        func lowerKeyboard(of searchBar: UISearchBar) {
            // NOTE: resigning moves the keyboard at once; inside `updateUIView` that lands mid-update, which SwiftUI
            // reports as a cycle and can hang on until the system kills the app.
            Task {
                if !parent.isFocused { searchBar.resignFirstResponder() }
            }
        }

        func searchBar(_: UISearchBar, textDidChange searchText: String) {
            parent.text = searchText
        }

        func searchBarTextDidBeginEditing(_: UISearchBar) {
            parent.isFocused = true
        }

        func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
            // NOTE: the bar also loses the keyboard when its tab is left, which happens during a SwiftUI update.
            Task {
                if parent.isFocused, !searchBar.isFirstResponder { parent.isFocused = false }
            }
        }

        func searchBarSearchButtonClicked(_: UISearchBar) {
            // The keyboard stays until the search runs; one that can't, such as a single letter, leaves it up.
            parent.onSubmit()
        }
    }
}

#Preview("Light") {
    @Previewable @State var text = ""
    @Previewable @State var isFocused = false
    SystemSearchBar(text: $text, isFocused: $isFocused, prompt: "Search restaurants", onSubmit: NoAction.run)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    @Previewable @State var text = "Seafood"
    @Previewable @State var isFocused = false
    SystemSearchBar(text: $text, isFocused: $isFocused, prompt: "Search restaurants", onSubmit: NoAction.run)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
