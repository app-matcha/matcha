//
//  SearchFailedView.swift
//  Matcha
//

import SwiftUI

/// Shown in place of the results when a search couldn't reach the server, so it never reads as "no results".
struct SearchFailedView: View {
    var body: some View {
        ContentUnavailableView {
            Label {
                Text("Couldn’t search", comment: "Explore search: title when the search fails")
            } icon: {
                Image(systemName: "wifi.exclamationmark")
            }
        } description: {
            Text(
                "Check your connection and try again.",
                comment: "Explore search: message when the search fails"
            )
        }
    }
}

#Preview {
    SearchFailedView()
}
