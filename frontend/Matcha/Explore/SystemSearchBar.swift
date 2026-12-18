//
//  SystemSearchBar.swift
//  Matcha
//

import SwiftUI
import UIKit

/// The system search bar, for a search field that lives inside our own views rather than a navigation bar.
///
/// SwiftUI's `searchable` puts the same bar in the navigation bar or toolbar only, and Explore's sheet has neither,
/// so this wraps `UISearchBar` to look and behave like search in Saved: the glass field, its clear button and the
/// round close button beside it while typing.
struct SystemSearchBar: UIViewRepresentable {
    @Binding var text: String
    /// True while the field is being typed in; setting it false lowers the keyboard.
    @Binding var isFocused: Bool
    let prompt: String
    let onSubmit: () -> Void
    /// Called when the close button beside the field is tapped.
    let onCancel: () -> Void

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
        searchBar.placeholder = prompt
        if !isFocused && searchBar.isFirstResponder { searchBar.resignFirstResponder() }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISearchBar, context: Context) -> CGSize? {
        let width = proposal.width ?? uiView.intrinsicContentSize.width
        let fitting = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: fitting.height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UISearchBarDelegate {
        var parent: SystemSearchBar

        init(parent: SystemSearchBar) {
            self.parent = parent
        }

        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            parent.text = searchText
        }

        func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
            searchBar.setShowsCancelButton(true, animated: true)
            parent.isFocused = true
        }

        func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
            searchBar.setShowsCancelButton(false, animated: true)
            parent.isFocused = false
        }

        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
            parent.onSubmit()
        }

        func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
            parent.onCancel()
        }
    }
}

#Preview("Light") {
    @Previewable @State var text = ""
    @Previewable @State var isFocused = false
    SystemSearchBar(text: $text, isFocused: $isFocused, prompt: "Search restaurants", onSubmit: {}, onCancel: {})
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    @Previewable @State var text = "Seafood"
    @Previewable @State var isFocused = false
    SystemSearchBar(text: $text, isFocused: $isFocused, prompt: "Search restaurants", onSubmit: {}, onCancel: {})
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
