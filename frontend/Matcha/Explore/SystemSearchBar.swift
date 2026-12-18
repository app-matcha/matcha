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
    /// Where the keyboard's top edge sits in the window, or infinity while it's closed.
    @Binding var keyboardTop: Double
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
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        context.coordinator.searchBar = searchBar
        return searchBar
    }

    func updateUIView(_ searchBar: UISearchBar, context: Context) {
        context.coordinator.parent = self
        if searchBar.text != text { searchBar.text = text }
        searchBar.placeholder = prompt
        if !isFocused && searchBar.isFirstResponder { context.coordinator.lowerKeyboard() }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UISearchBar, context: Context) -> CGSize? {
        let width = proposal.width ?? uiView.intrinsicContentSize.width
        let fitting = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: fitting.height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    @MainActor
    final class Coordinator: NSObject, UISearchBarDelegate {
        var parent: SystemSearchBar
        weak var searchBar: UISearchBar?
        /// True between the clear button emptying an unfocused field and the field asking to start editing.
        private var isClearingWithoutEditing = false

        init(parent: SystemSearchBar) {
            self.parent = parent
        }

        /// Lowers the keyboard once SwiftUI has finished the update that asked for it.
        ///
        /// NOTE: giving up the keyboard moves it at once, which makes the system redraw SwiftUI's views and tells us
        /// its new frame. Inside `updateUIView` both land in the middle of SwiftUI's own update, which it reports as
        /// a cycle and can hang on until the system kills the app.
        func lowerKeyboard() {
            Task { @MainActor in
                guard let searchBar, !parent.isFocused, searchBar.isFirstResponder else { return }
                searchBar.resignFirstResponder()
            }
        }

        @objc func keyboardWillChangeFrame(_ notification: Notification) {
            guard let window = searchBar?.window,
                  let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
            else { return }
            let keyboard = window.convert(frame, from: nil)
            let top = keyboard.minY < window.bounds.maxY ? keyboard.minY : .infinity
            // NOTE: the keyboard can move while SwiftUI is updating, and state can't be written then.
            Task { @MainActor in parent.keyboardTop = top }
        }

        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            // NOTE: the clear button empties the field and then starts editing it. Tapped while the keyboard is
            // down, it's a way out of what the field shows, so it shouldn't raise the keyboard as well.
            if searchText.isEmpty && !searchBar.isFirstResponder { isClearingWithoutEditing = true }
            parent.text = searchText
        }

        func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
            defer { isClearingWithoutEditing = false }
            return !isClearingWithoutEditing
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
    @Previewable @State var keyboardTop = Double.infinity
    SystemSearchBar(
        text: $text,
        isFocused: $isFocused,
        keyboardTop: $keyboardTop,
        prompt: "Search restaurants",
        onSubmit: {},
        onCancel: {}
    )
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    @Previewable @State var text = "Seafood"
    @Previewable @State var isFocused = false
    @Previewable @State var keyboardTop = Double.infinity
    SystemSearchBar(
        text: $text,
        isFocused: $isFocused,
        keyboardTop: $keyboardTop,
        prompt: "Search restaurants",
        onSubmit: {},
        onCancel: {}
    )
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
